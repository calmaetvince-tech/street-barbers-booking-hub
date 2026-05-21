-- Enforce shop hours (10:00–21:00, 30-min slots) and barber schedule on all public bookings.
-- Remove erroneous early-morning test booking.

DELETE FROM public.bookings
 WHERE id = '3bfa6e36-ad0a-471f-9825-891611e5ce88';

-- Align default barber hours with site copy (Mon–Sat 10:00–21:00)
UPDATE public.barber_working_hours
   SET end_time = '21:00'::time
 WHERE is_working = true
   AND end_time < '21:00'::time;

CREATE OR REPLACE FUNCTION public.assert_booking_within_schedule(
  p_barber_id    uuid,
  p_booking_date date,
  p_booking_time time without time zone,
  p_duration_min int
)
RETURNS void
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_dow          int;
  v_start        time;
  v_end          time;
  v_is_working   boolean;
  v_minute       int;
  v_start_min    int;
  v_end_min      int;
  v_booking_min  int;
  v_booking_end  int;
BEGIN
  v_minute := EXTRACT(MINUTE FROM p_booking_time)::int;
  IF v_minute NOT IN (0, 30) THEN
    RAISE EXCEPTION 'Bookings must start on the hour or half-hour (:00 or :30)'
      USING ERRCODE = '22023';
  END IF;

  v_booking_min := EXTRACT(HOUR FROM p_booking_time)::int * 60 + v_minute;
  IF v_booking_min < 10 * 60 OR v_booking_min > 21 * 60 THEN
    RAISE EXCEPTION 'Bookings are only available between 10:00 and 21:00'
      USING ERRCODE = '22023';
  END IF;

  v_booking_end := v_booking_min + COALESCE(p_duration_min, 30);
  IF v_booking_end > 21 * 60 THEN
    RAISE EXCEPTION 'This service would end after closing time (21:00)'
      USING ERRCODE = '22023';
  END IF;

  SELECT o.start_time, o.end_time, o.is_working
    INTO v_start, v_end, v_is_working
    FROM public.barber_schedule_overrides o
   WHERE o.barber_id = p_barber_id
     AND o.override_date = p_booking_date;

  IF NOT FOUND THEN
    v_dow := EXTRACT(DOW FROM p_booking_date)::int;
    SELECT wh.start_time, wh.end_time, wh.is_working
      INTO v_start, v_end, v_is_working
      FROM public.barber_working_hours wh
     WHERE wh.barber_id = p_barber_id
       AND wh.day_of_week = v_dow;
  END IF;

  IF NOT FOUND OR v_is_working IS NOT TRUE THEN
    RAISE EXCEPTION 'Barber is not available on this date'
      USING ERRCODE = '22023';
  END IF;

  v_start_min := EXTRACT(HOUR FROM v_start)::int * 60 + EXTRACT(MINUTE FROM v_start)::int;
  v_end_min   := EXTRACT(HOUR FROM v_end)::int * 60 + EXTRACT(MINUTE FROM v_end)::int;

  IF v_booking_min < v_start_min OR v_booking_end > v_end_min THEN
    RAISE EXCEPTION 'Selected time is outside this barber''s working hours'
      USING ERRCODE = '22023';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.create_booking(
  p_location_id    uuid,
  p_service_id     uuid,
  p_barber_id      uuid,
  p_booking_date   date,
  p_booking_time   time without time zone,
  p_customer_name  text,
  p_customer_phone text,
  p_customer_email text
)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $$
DECLARE
  v_id       uuid;
  v_duration int;
  v_price    numeric;
  v_start    int;
  v_end      int;
BEGIN
  SELECT duration_minutes, price
    INTO v_duration, v_price
    FROM public.services
   WHERE id = p_service_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Invalid service' USING ERRCODE = '22023';
  END IF;

  PERFORM public.assert_booking_within_schedule(
    p_barber_id, p_booking_date, p_booking_time, v_duration
  );

  v_start := (EXTRACT(HOUR FROM p_booking_time)::int * 60)
           + EXTRACT(MINUTE FROM p_booking_time)::int;
  v_end := v_start + COALESCE(v_duration, 30);

  IF EXISTS (
    SELECT 1
      FROM public.bookings b
     WHERE b.barber_id = p_barber_id
       AND b.booking_date = p_booking_date
       AND b.status NOT IN ('cancelled')
       AND (
         v_start < (
           (EXTRACT(HOUR FROM b.booking_time)::int * 60)
           + EXTRACT(MINUTE FROM b.booking_time)::int
           + COALESCE(b.duration_at_booking, 30)
         )
         AND (
           (EXTRACT(HOUR FROM b.booking_time)::int * 60)
           + EXTRACT(MINUTE FROM b.booking_time)::int
         ) < v_end
       )
  ) THEN
    RAISE EXCEPTION 'This time overlaps an existing booking'
      USING ERRCODE = '23505';
  END IF;

  INSERT INTO public.bookings (
    location_id, service_id, barber_id,
    booking_date, booking_time,
    customer_name, customer_phone, customer_email,
    duration_at_booking, price_at_booking,
    status
  ) VALUES (
    p_location_id, p_service_id, p_barber_id,
    p_booking_date, p_booking_time,
    p_customer_name, p_customer_phone, p_customer_email,
    v_duration, v_price,
    'pending'
  )
  RETURNING id INTO v_id;

  RETURN v_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_booking_insert()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  svc RECORD;
  barber_loc UUID;
  trimmed_name TEXT;
BEGIN
  IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(), 'admin') THEN
    IF NEW.customer_name IS NULL THEN
      RAISE EXCEPTION 'Name is required';
    END IF;
    trimmed_name := btrim(NEW.customer_name);
    IF length(trimmed_name) < 2 OR length(trimmed_name) > 50 THEN
      RAISE EXCEPTION 'Name must be between 2 and 50 characters';
    END IF;

    IF NEW.customer_phone IS NULL OR NEW.customer_phone !~ '^(69[0-9]{8}|2[0-9]{9})$' THEN
      RAISE EXCEPTION 'Phone must be a valid Greek number (10 digits, starting with 69 or 2)';
    END IF;

    IF NEW.booking_date IS NULL OR NEW.booking_date < CURRENT_DATE THEN
      RAISE EXCEPTION 'Booking date must be today or in the future';
    END IF;
    IF NEW.booking_date > CURRENT_DATE + INTERVAL '90 days' THEN
      RAISE EXCEPTION 'Booking date too far in the future';
    END IF;
    IF NEW.booking_time IS NULL THEN
      RAISE EXCEPTION 'Booking time required';
    END IF;

    SELECT id, price, duration_minutes INTO svc FROM public.services WHERE id = NEW.service_id;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Invalid service';
    END IF;

    SELECT location_id INTO barber_loc FROM public.barbers WHERE id = NEW.barber_id;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'Invalid barber';
    END IF;
    IF barber_loc IS DISTINCT FROM NEW.location_id THEN
      RAISE EXCEPTION 'Barber does not belong to this location';
    END IF;

    PERFORM public.assert_booking_within_schedule(
      NEW.barber_id, NEW.booking_date, NEW.booking_time, svc.duration_minutes
    );

    NEW.status := 'confirmed';
    NEW.price_at_booking := svc.price;
    NEW.duration_at_booking := svc.duration_minutes;
    NEW.customer_name := trimmed_name;
    NEW.customer_phone := btrim(NEW.customer_phone);
  END IF;

  RETURN NEW;
END;
$$;

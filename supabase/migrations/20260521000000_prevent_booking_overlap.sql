-- Reject bookings that overlap an existing active appointment for the same barber.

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

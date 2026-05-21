-- Street Barbers roster: Center (4) + Ialyssos (3) with Instagram handles

ALTER TABLE public.barbers
  ADD COLUMN IF NOT EXISTS instagram_handle TEXT;

COMMENT ON COLUMN public.barbers.instagram_handle IS
  'Instagram username without @ — shown in booking flow and admin.';

-- Street Barbers Center (4 barbers)
UPDATE public.barbers SET
  name = 'Giohan',
  instagram_handle = 'giohannn'
WHERE id = '25b768e8-e21a-4b73-aefe-ab7180ac03f5';

UPDATE public.barbers SET
  name = 'Kyriakos',
  instagram_handle = 'kyriakos.pattas'
WHERE id = 'c7542807-fb47-4c87-b1e8-b15113671042';

UPDATE public.barbers SET
  name = 'Gab',
  instagram_handle = 'gab_.cuts'
WHERE id = '994ebf5a-74d0-4413-ab68-4df096c0b99c';

-- 4th Center barber (Milatos)
INSERT INTO public.barbers (location_id, name, instagram_handle)
SELECT 'f7de9fac-3ea7-4314-813a-bc332a3a783b', 'Milatos', '_.milatos._k'
WHERE NOT EXISTS (
  SELECT 1 FROM public.barbers
  WHERE location_id = 'f7de9fac-3ea7-4314-813a-bc332a3a783b'
    AND instagram_handle = '_.milatos._k'
);

-- If insert ran, seed working hours for the new barber
INSERT INTO public.barber_working_hours (barber_id, day_of_week, start_time, end_time, is_working)
SELECT b.id, d.day, '10:00'::time, '21:00'::time, CASE WHEN d.day = 0 THEN false ELSE true END
FROM public.barbers b
CROSS JOIN (SELECT generate_series(0, 6) AS day) d
WHERE b.instagram_handle = '_.milatos._k'
  AND b.location_id = 'f7de9fac-3ea7-4314-813a-bc332a3a783b'
ON CONFLICT (barber_id, day_of_week) DO NOTHING;

-- Street Barbers Ialyssos (3 barbers)
UPDATE public.barbers SET
  name = 'Ilias',
  instagram_handle = 'ilias_mavroudis'
WHERE id = '6f104215-5b2e-469d-859e-aabaec492614';

UPDATE public.barbers SET
  name = 'Giorgos',
  instagram_handle = 'giorgos.zalo'
WHERE id = 'd89ab419-388b-4646-9f90-255602e003be';

UPDATE public.barbers SET
  name = 'Dimitris',
  instagram_handle = 'dhmhtras_'
WHERE id = '57df19c2-0c16-4cab-b2c6-43c44af6ac6f';

-- Barber panel login convention (password set in Supabase Auth, not in SQL):
--   email: {barber_name_lowercase}@gmail.com
--   password: Barber2026! (temporary shared password)
-- Giohan (owner) uses admin panel only — no barber login.

UPDATE public.barbers SET email = 'kyriakos@gmail.com' WHERE instagram_handle = 'kyriakos.pattas';
UPDATE public.barbers SET email = 'gab@gmail.com' WHERE instagram_handle = 'gab_.cuts';
UPDATE public.barbers SET email = 'ilias@gmail.com' WHERE instagram_handle = 'ilias_mavroudis';
UPDATE public.barbers SET email = 'giorgos@gmail.com' WHERE instagram_handle = 'giorgos.zalo';
UPDATE public.barbers SET email = 'dimitris@gmail.com' WHERE instagram_handle = 'dhmhtras_';
UPDATE public.barbers SET email = 'milatos@gmail.com' WHERE instagram_handle = '_.milatos._k';

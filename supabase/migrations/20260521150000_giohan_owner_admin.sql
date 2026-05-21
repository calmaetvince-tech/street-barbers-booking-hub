-- Giohan (@giohannn) is the owner — uses admin dashboard, not barber panel.
-- Still appears as a bookable barber at Center for customers.

UPDATE public.barbers SET
  name = 'Giohan',
  user_id = NULL
WHERE instagram_handle = 'giohannn';

-- Owner login: nikos@streetbarbers.gr auth account → admin only
DELETE FROM public.user_roles
 WHERE user_id = 'f7c276b1-c1c5-435d-8f26-6fea49b7e432'
   AND role = 'barber';

INSERT INTO public.user_roles (user_id, role)
VALUES ('f7c276b1-c1c5-435d-8f26-6fea49b7e432', 'admin')
ON CONFLICT (user_id, role) DO NOTHING;

/** Giohan (@giohannn) — owner; admin panel shows his bookings separately from the team. */
export const OWNER_INSTAGRAM_HANDLE = "giohannn";

export type BarberRef = {
  id: string;
  name: string;
  location_id: string;
  instagram_handle?: string | null;
};

export const getOwnerBarber = (barbers: BarberRef[]) =>
  barbers.find((b) => b.instagram_handle === OWNER_INSTAGRAM_HANDLE) ??
  barbers.find((b) => b.name.trim().toLowerCase() === "giohan") ??
  null;

export const getTeamBarbers = (barbers: BarberRef[]) => {
  const owner = getOwnerBarber(barbers);
  if (!owner) return barbers;
  return barbers.filter((b) => b.id !== owner.id);
};

export const splitBookingsByOwner = <T extends { barber_id: string }>(
  bookings: T[],
  ownerBarberId: string | null | undefined,
) => {
  if (!ownerBarberId) {
    return { ownerBookings: [] as T[], teamBookings: bookings };
  }
  return {
    ownerBookings: bookings.filter((b) => b.barber_id === ownerBarberId),
    teamBookings: bookings.filter((b) => b.barber_id !== ownerBarberId),
  };
};

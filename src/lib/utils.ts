import { clsx, type ClassValue } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

/** 24h time from DB (e.g. "17:30:00") with AM/PM label to avoid 05:30 vs 5:30 PM confusion */
export function formatBookingTimeDisplay(time: string): string {
  const t = time?.length >= 5 ? time.substring(0, 5) : time;
  const [h, m] = t.split(":").map(Number);
  if (Number.isNaN(h) || Number.isNaN(m)) return t;
  const period = h >= 12 ? "PM" : "AM";
  const h12 = h % 12 || 12;
  const label = `${h12}:${String(m).padStart(2, "0")} ${period}`;
  if (h < 10 || h > 21 || (h === 21 && m > 0)) {
    return `${t} (${label}) — outside shop hours`;
  }
  return `${t} (${label})`;
}

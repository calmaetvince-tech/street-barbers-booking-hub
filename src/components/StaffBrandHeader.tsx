import BrandLogo from "@/components/BrandLogo";
import { cn } from "@/lib/utils";

type StaffBrandHeaderProps = {
  subtitle?: string;
  centered?: boolean;
  size?: "sm" | "lg";
  className?: string;
};

/** SB monogram + white title for staff (admin / barber) pages. */
const StaffBrandHeader = ({
  subtitle,
  centered = false,
  size = "sm",
  className,
}: StaffBrandHeaderProps) => {
  const logoSize = size === "lg" ? "h-16 w-16" : "h-10 w-10 sm:h-11 sm:w-11";
  const titleSize = size === "lg" ? "text-3xl" : "text-2xl md:text-3xl";

  return (
    <div
      className={cn(
        "flex gap-3",
        centered ? "flex-col items-center text-center" : "items-center",
        className,
      )}
    >
      <BrandLogo className={cn(logoSize, "object-contain shrink-0")} />
      <div className={centered ? "space-y-1" : undefined}>
        <h1
          className={cn("tracking-[0.12em] sm:tracking-wider text-white leading-none", titleSize)}
          style={{ fontFamily: "'Cormorant Garamond', serif", fontWeight: 700 }}
        >
          STREET BARBERS
        </h1>
        {subtitle ? (
          <p className="text-white text-xs sm:text-sm font-body">{subtitle}</p>
        ) : null}
      </div>
    </div>
  );
};

export default StaffBrandHeader;

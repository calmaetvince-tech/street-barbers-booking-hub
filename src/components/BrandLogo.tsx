import logoEvolution from "@/assets/evolution.png";

type BrandLogoProps = {
  className?: string;
  alt?: string;
};

/** Street Barbers evolution mark (ape → barber chair). */
const BrandLogo = ({
  className = "h-9 w-auto max-w-[160px] object-contain object-left",
  alt = "Street Barbers",
}: BrandLogoProps) => (
  <img src={logoEvolution} alt={alt} className={className} width={320} height={80} decoding="async" />
);

export default BrandLogo;

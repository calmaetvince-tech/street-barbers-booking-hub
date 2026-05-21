import logoMonogram from "@/assets/logo-monogram.png";

type BrandLogoProps = {
  className?: string;
  alt?: string;
};

/** Street Barbers SB monogram. */
const BrandLogo = ({
  className = "h-9 w-9 object-contain object-left",
  alt = "Street Barbers",
}: BrandLogoProps) => (
  <img src={logoMonogram} alt={alt} className={className} width={36} height={36} decoding="async" />
);

export default BrandLogo;

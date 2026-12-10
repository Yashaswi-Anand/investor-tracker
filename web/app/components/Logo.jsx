/**
 * Brand mark: three rising candlesticks, the newest and brightest one the
 * fresh listing. Same drawing as the app icon (tools/make_icons.py), with
 * the wicks a touch thicker so they survive at header size.
 * Inline SVG so it is crisp at any size and inherits currentColor
 * (white on the gradient header, brand colour elsewhere).
 */
export function LogoMark({ size = 22, className = "" }) {
  return (
    <svg
      viewBox="0 0 32 32"
      width={size}
      height={size}
      className={className}
      aria-hidden="true"
      fill="currentColor"
      stroke="currentColor"
      strokeWidth="1.8"
      strokeLinecap="round"
    >
      <g opacity="0.45">
        <path d="M7.08 16.6 V29.1" />
        <rect x="4.38" y="19.17" width="5.39" height="7.35" rx="1.3" stroke="none" />
      </g>
      <g opacity="0.72">
        <path d="M16 10.7 V24.7" />
        <rect x="13.3" y="13.28" width="5.39" height="8.83" rx="1.3" stroke="none" />
      </g>
      <path d="M24.92 2.9 V19.7" />
      <rect x="22.23" y="5.48" width="5.39" height="11.68" rx="1.3" stroke="none" />
    </svg>
  );
}

export default function Logo({ tagline = "IPO Tracker" }) {
  return (
    <>
      <span className="brand-mark">
        <LogoMark />
      </span>
      <span className="brand-text">
        <span className="brand-name">IPO Investor</span>
        <span className="brand-tag">{tagline}</span>
      </span>
    </>
  );
}

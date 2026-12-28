export function BrandMark({ size = 36 }: { size?: number }) {
  return (
    <svg
      className="brand-mark"
      width={size}
      height={size}
      viewBox="0 0 36 36"
      aria-hidden="true"
      focusable="false"
    >
      <rect width="36" height="36" rx="10" fill="var(--color-accent-300)" />
      <path
        d="M8.5 18.8 18 11l9.5 7.8"
        fill="none"
        stroke="var(--color-primary-800)"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      <path
        d="M11.5 17.5V25h13v-7.5"
        fill="none"
        stroke="var(--color-primary-800)"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      <path
        d="M15.6 25v-4.6h4.8V25"
        fill="none"
        stroke="var(--color-primary-800)"
        strokeWidth="2.2"
        strokeLinejoin="round"
      />
    </svg>
  );
}

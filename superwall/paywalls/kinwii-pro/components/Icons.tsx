import type { ReactNode } from "react";

export type Benefit = "goals" | "days" | "insights" | "prompts" | "ai";

const icon = (children: ReactNode) => (
  <svg
    viewBox="0 0 24 24"
    width="20"
    height="20"
    fill="none"
    stroke="currentColor"
    strokeWidth="1.9"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    {children}
  </svg>
);

export const benefitIcons: Record<Benefit, ReactNode> = {
  goals: icon(
    <>
      <path d="M5 21V4" />
      <path d="M5 4h11l-2 4 2 4H5" />
    </>,
  ),
  days: icon(
    <path d="M18.2 8.5c-2.4 0-4 3.5-6.2 3.5S8.2 8.5 5.8 8.5a3.5 3.5 0 0 0 0 7c2.4 0 4-3.5 6.2-3.5s3.8 3.5 6.2 3.5a3.5 3.5 0 0 0 0-7Z" />,
  ),
  insights: icon(
    <>
      <path d="m3 17 5-5 4 4 8-8" />
      <path d="M15 8h5v5" />
    </>,
  ),
  prompts: icon(
    <>
      <path d="M4 6h12M4 11h9M4 16h5" />
      <path d="m14 19 6-6 1.5 1.5-6 6H14v-1.5Z" />
    </>,
  ),
  ai: icon(
    <>
      <path d="M10 3.5 11.6 8 16 9.5 11.6 11 10 15.5 8.4 11 4 9.5 8.4 8 10 3.5Z" />
      <path d="M18 14.5 18.8 16.7 21 17.5 18.8 18.3 18 20.5 17.2 18.3 15 17.5 17.2 16.7 18 14.5Z" />
    </>,
  ),
};

export function CloseIcon() {
  return (
    <svg viewBox="0 0 16 16" width="20" height="20" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" aria-hidden="true">
      <path d="M4 4 12 12M12 4 4 12" />
    </svg>
  );
}

export function CheckIcon() {
  return (
    <svg viewBox="0 0 16 16" width="14" height="14" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="m3.5 8.5 3 3 6-7" />
    </svg>
  );
}

export function LockIcon() {
  return (
    <svg viewBox="0 0 16 16" width="13" height="13" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="3" y="7" width="10" height="7" rx="2" />
      <path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2" />
    </svg>
  );
}

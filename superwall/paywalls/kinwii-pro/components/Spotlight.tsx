import { benefitIcons } from "./Icons";

export type SpotlightKind = "ai" | "prompts";

/**
 * One Pro feature shown working, small, beside the close button: a repeated
 * mistake the AI week summary caught, or a reflection question of the
 * person's own being answered. The example is decorative; screen readers
 * get the label and the caption.
 */
export function Spotlight({
  kind,
  labels,
}: {
  kind: SpotlightKind;
  labels: { label: string; caption: string; example: string };
}) {
  return (
    <section className="spotlight" data-kind={kind} aria-label={`${labels.label}. ${labels.caption}`}>
      <div className="spotlight-card" aria-hidden="true">
        <p className="spotlight-label">
          <span className="spotlight-icon">{benefitIcons[kind]}</span>
          {labels.label}
        </p>
        {kind === "ai" ? (
          <p className="spotlight-repeat">
            <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M17 2l4 4-4 4" />
              <path d="M3 11V9a3 3 0 0 1 3-3h15" />
              <path d="M7 22l-4-4 4-4" />
              <path d="M21 13v2a3 3 0 0 1-3 3H3" />
            </svg>
            <span>{labels.example}</span>
          </p>
        ) : (
          <p className="spotlight-question">
            <span>{labels.example}</span>
            <span className="spotlight-caret" />
          </p>
        )}
      </div>
      <svg className="art-spark" viewBox="0 0 24 24" width="18" height="18" aria-hidden="true">
        <path d="M12 2 13.9 9.1 21 11 13.9 12.9 12 20 10.1 12.9 3 11 10.1 9.1 12 2Z" fill="currentColor" />
      </svg>
    </section>
  );
}

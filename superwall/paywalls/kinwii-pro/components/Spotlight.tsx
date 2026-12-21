import { benefitIcons } from "./Icons";

export type SpotlightKind = "ai" | "prompts";

/**
 * One Pro feature shown working, in the hero where the illustration was: the
 * AI week summary with a repeated mistake it caught, or a reflection prompt
 * of the person's own with an answer being written. The example is
 * decorative; screen readers get the label and the caption.
 */
export function Spotlight({
  kind,
  labels,
}: {
  kind: SpotlightKind;
  labels: { label: string; caption: string; line1: string; line2: string };
}) {
  return (
    <section className="spotlight" data-kind={kind} aria-label={`${labels.label}. ${labels.caption}`}>
      <svg className="art-spark" viewBox="0 0 24 24" width="22" height="22" aria-hidden="true">
        <path d="M12 2 13.9 9.1 21 11 13.9 12.9 12 20 10.1 12.9 3 11 10.1 9.1 12 2Z" fill="currentColor" />
      </svg>
      <div className="spotlight-card" aria-hidden="true">
        <p className="spotlight-label">
          <span className="spotlight-icon">{benefitIcons[kind]}</span>
          {labels.label}
        </p>
        {kind === "ai" ? (
          <>
            <p className="spotlight-summary">{labels.line1}</p>
            <p className="spotlight-repeat">
              <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                <path d="M17 2l4 4-4 4" />
                <path d="M3 11V9a3 3 0 0 1 3-3h15" />
                <path d="M7 22l-4-4 4-4" />
                <path d="M21 13v2a3 3 0 0 1-3 3H3" />
              </svg>
              <span>{labels.line2}</span>
            </p>
          </>
        ) : (
          <>
            <p className="spotlight-question">{labels.line1}</p>
            <p className="spotlight-answer">
              <span>{labels.line2}</span>
              <span className="spotlight-caret" />
            </p>
          </>
        )}
      </div>
    </section>
  );
}

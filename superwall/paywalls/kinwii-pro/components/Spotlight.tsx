import { benefitIcons } from "./Icons";

export type SpotlightKind = "ai" | "prompts";

/**
 * One Pro feature shown working, beside the close button: the AI weekly
 * coach's summary line and a tip, or a reflection question of the person's
 * own with the answer being typed. Short phones drop the detail line. The example is decorative; screen readers
 * get the label and the caption.
 */
export function Spotlight({
  kind,
  labels,
}: {
  kind: SpotlightKind;
  labels: { label: string; caption: string; example: string; detail: string };
}) {
  return (
    <section
      className="spotlight"
      data-kind={kind}
      aria-label={`${labels.label}. ${labels.caption}`}
    >
      <div className="spotlight-card" aria-hidden="true">
        <p className="spotlight-label">
          <span className="spotlight-icon">{benefitIcons[kind]}</span>
          {labels.label}
        </p>
        {kind === "ai" ? (
          <>
            <p className="spotlight-detail">{labels.detail}</p>
            <p className="spotlight-tip">
              <svg
                viewBox="0 0 24 24"
                width="14"
                height="14"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M9 18h6" />
                <path d="M10 21h4" />
                <path d="M12 3a6 6 0 0 0-3.6 10.8c.6.5 1 1.2 1 2V16h5.2v-.2c0-.8.4-1.5 1-2A6 6 0 0 0 12 3Z" />
              </svg>
              <span>{labels.example}</span>
            </p>
          </>
        ) : (
          <>
            <p className="spotlight-question">{labels.example}</p>
            <p className="spotlight-detail">
              <span>{labels.detail}</span>
              <span className="spotlight-caret" />
            </p>
          </>
        )}
      </div>
      <svg
        className="art-spark"
        viewBox="0 0 24 24"
        width="18"
        height="18"
        aria-hidden="true"
      >
        <path
          d="M12 2 13.9 9.1 21 11 13.9 12.9 12 20 10.1 12.9 3 11 10.1 9.1 12 2Z"
          fill="currentColor"
        />
      </svg>
    </section>
  );
}

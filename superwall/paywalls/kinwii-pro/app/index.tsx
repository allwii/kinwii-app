import * as React from "react";
import {
  useActions,
  useHaptics,
  useProducts,
  usePurchase,
  useSuperwallSnapshot,
  useTranslation,
  useVariables,
} from "superwall/hooks";
import { benefitIcons, CheckIcon, CloseIcon, LockIcon, type Benefit } from "../components/Icons";
import { TodayArt } from "../components/TodayArt";

type Plan = "yearly" | "monthly";

/** A whole percent in the catalog's locale; the browser's default if the engine doesn't know it. */
const formatPercent = (share: number, locale: string) => {
  const options = { style: "percent", maximumFractionDigits: 0 } as const;
  try {
    return new Intl.NumberFormat(locale, options).format(share);
  } catch {
    return new Intl.NumberFormat(undefined, options).format(share);
  }
};
const PLANS: Plan[] = ["yearly", "monthly"];

const TERMS = "https://kinwii.com/terms";
const PRIVACY = "https://kinwii.com/privacy";

/** Which placement opened it decides the headline: the limit hit, or the general offer. */
type Reason = "goal" | "planning" | "default";
const reasonFor = (placement: unknown): Reason =>
  placement === "goal_limit" ? "goal" : placement === "planning_limit" ? "planning" : "default";

/**
 * Kinwii Pro: the yearly and monthly plans side by side, closable. The app
 * sets the `ai_available` user attribute, so AI summaries are only promised
 * on phones that can run them.
 */
export default function Index() {
  const { close, restore, openUrl } = useActions();
  const { getProduct } = useProducts();
  const { purchase } = usePurchase();
  const { t, locale } = useTranslation();
  const haptics = useHaptics();
  const { user, params } = useVariables();
  // The SDK preloads paywalls hidden: the entrance waits for paywall_open.
  // If that event is late, the content still shows after a moment.
  const paywallOpen = useSuperwallSnapshot().paywall !== undefined;
  const [fallbackOpen, setFallbackOpen] = React.useState(false);
  React.useEffect(() => {
    const id = setTimeout(() => setFallbackOpen(true), 1200);
    return () => clearTimeout(id);
  }, []);
  const opened = paywallOpen || fallbackOpen;

  const [plan, setPlan] = React.useState<Plan>("yearly");
  // One line for an outcome worth saying; nothing for a closed store sheet.
  const [notice, setNotice] = React.useState<string>();

  const reason = reasonFor(params.event_name);
  const benefits: Benefit[] = ["goals", "days", "insights", "prompts"];
  if (user.ai_available === true || user.ai_available === "true") benefits.push("ai");

  const v = { yearly: getProduct("yearly")?.variables, monthly: getProduct("monthly")?.variables };

  // The saving from the store's raw prices; nothing when either is missing.
  const saving = (() => {
    const yearly = Number(v.yearly?.rawPrice);
    const monthly = Number(v.monthly?.rawPrice);
    if (!(yearly > 0 && monthly > 0)) return undefined;
    const share = 1 - yearly / (monthly * 12);
    return share >= 0.05
      ? // The paywall's language, not the browser's: "33 %" in French, "٪٣٣" in Arabic.
        formatPercent(share, locale)
      : undefined;
  })();

  const fine = (() => {
    const p = v[plan];
    // The period word is the catalog's: the store's is only translated in some languages.
    return p?.price ? t("fine.billed", { price: p.price, period: t(`period.${plan}`) }) : t("fine.renews");
  })();

  const choose = (next: Plan) => {
    if (next === plan) return;
    haptics.selection();
    setNotice(undefined);
    setPlan(next);
  };

  const doRestore = async () => {
    haptics.light();
    setNotice(undefined);
    // "Nothing to restore" and a store error both resolve `failed`; the copy covers both.
    const result = await restore();
    if (result.status === "restored") haptics.success();
    setNotice(result.status === "restored" ? t("notice.restored") : t("notice.restoreFailed"));
  };

  return (
    <main className="page" data-open={opened ? "" : undefined}>
      <header className="hero">
        <div className="hero-glow" aria-hidden="true" />
        <div className="hero-bar">
          <button
            type="button"
            className="close"
            aria-label={t("close")}
            onClick={() => {
              haptics.light();
              close();
            }}
          >
            <CloseIcon />
          </button>
        </div>
        <TodayArt
          labels={{
            today: t("art.today"),
            tasks: [t("art.task1"), t("art.task2"), t("art.task3")],
            reflected: t("art.reflected"),
            goal: t("art.goal"),
          }}
        />
        <div className="hero-text">
          <p className="eyebrow">{t("eyebrow")}</p>
          <h1>{t(`title.${reason}`)}</h1>
          <p className="subtitle">{t(`subtitle.${reason}`)}</p>
        </div>
      </header>

      <ul className="benefits">
        {benefits.map((b) => (
          <li key={b}>
            <span className="benefit-icon">{benefitIcons[b]}</span>
            <span className="benefit-text">{t(`benefits.${b}.title`)}</span>
          </li>
        ))}
      </ul>

      <div className="actions">
        <div className="plans" role="radiogroup" aria-label={t("plansLabel")}>
          {PLANS.map((p) => {
            const vars = v[p];
            const caption =
              p === "yearly"
                ? vars?.monthlyPrice
                  ? t("plan.perMonth", { price: vars.monthlyPrice })
                  : t("plan.yearlyCaption")
                : t("plan.monthlyCaption");
            return (
              <button
                key={p}
                type="button"
                role="radio"
                aria-checked={plan === p}
                data-selected={plan === p ? "" : undefined}
                className="plan"
                onClick={() => choose(p)}
              >
                <span className="plan-ring" aria-hidden="true" />
                {p === "yearly" && saving ? (
                  <span className="plan-badge">{t("badge.save", { pct: saving })}</span>
                ) : null}
                <span className="plan-head">
                  <span className="plan-name">{t(`plan.${p}`)}</span>
                  <span className="plan-check" aria-hidden="true">
                    <CheckIcon />
                  </span>
                </span>
                <span className="plan-price">{vars?.price ?? "—"}</span>
                <span className="plan-caption">{caption}</span>
              </button>
            );
          })}
        </div>

        {notice ? (
          <p className="notice" role="status">
            {notice}
          </p>
        ) : null}
        <button
          type="button"
          className="cta"
          onClick={async () => {
            haptics.light();
            setNotice(undefined);
            // Never a loading state: the store sheet is the feedback and the SDK owns it.
            const result = await purchase(plan);
            if (result.status === "completed") haptics.success(); // the SDK dismisses the paywall
            else if (result.status === "failed") setNotice(t("notice.purchaseFailed")); // iOS only
            // abandoned: the sheet was closed — nothing changes, nothing is said
          }}
        >
          {t("cta")}
        </button>
        <p className="trust">
          <LockIcon />
          {t("trust")}
        </p>
        <p className="fine">{fine}</p>
        <nav className="links">
          <button type="button" onClick={doRestore}>
            {t("restore")}
          </button>
          <span aria-hidden="true">·</span>
          <button
            type="button"
            onClick={() => {
              haptics.light();
              openUrl(TERMS);
            }}
          >
            {t("terms")}
          </button>
          <span aria-hidden="true">·</span>
          <button
            type="button"
            onClick={() => {
              haptics.light();
              openUrl(PRIVACY);
            }}
          >
            {t("privacy")}
          </button>
        </nav>
      </div>
    </main>
  );
}

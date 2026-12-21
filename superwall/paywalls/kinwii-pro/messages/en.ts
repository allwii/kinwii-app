export default {
  close: "Close",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Turn every goal into real progress",
    goal: "Work on more than one goal",
    planning: "Keep your momentum going",
    prompts: "Reflect on what matters to you",
    insights: "See the patterns in your week",
  },
  subtitle: {
    default: "Unlimited goals, unlimited planning days, and insights from your reflections.",
    /** The default subtitle when the AI coach is the spotlit feature. */
    defaultAi: "Unlimited goals and planning days, and an AI coach that learns from your reflections.",
    goal: "The free plan focuses on one goal. Pro lets you pursue as many as you like.",
    planning: "You've used your free planning days. Pro keeps every day open.",
    prompts: "Write your own evening questions, and keep every goal and planning day open.",
    insights: "See which tasks keep slipping and why, with every goal and planning day open.",
  },
  /** One Pro feature shown working: a label, an example line (a tip from the AI coach, or the person's own question) and a detail line (the coach's summary, or the answer being typed). */
  spotlight: {
    ai: {
      label: "AI weekly coach",
      example: "Stay patient. Think long term.",
      detail: "Your best days started with a plan the night before.",
      caption: "Learns from your reflections and coaches you every week. Private, on your iPhone.",
    },
    prompts: {
      label: "Your own reflection prompts",
      example: "What drained my energy today?",
      detail: "Back-to-back calls. Tomorrow, a 10-minute break",
      caption: "Ask yourself the questions that matter to you, every evening.",
    },
  },
  benefits: {
    goals: { title: "Unlimited goals", detail: "Build the business, learn the skill, get fit, all at once" },
    days: { title: "Unlimited planning days", detail: "Plan and reflect every day, with no limit" },
    insights: { title: "Weekly insights", detail: "See which tasks keep getting pushed, and why" },
    prompts: { title: "Custom reflection prompts", detail: "Ask yourself the questions that matter to you" },
    ai: { title: "AI weekly coach", detail: "Private and on your phone, nothing sent anywhere" },
  },
  trust: "Private by design · No account · Cancel anytime",
  plansLabel: "Plans",
  plan: {
    yearly: "Yearly",
    monthly: "Monthly",
    perMonth: "{price} / month",
    price: "{price} / {period}",
    yearlyCaption: "Billed yearly",
    monthlyCaption: "Billed monthly",
  },
  /** The billing period in the fine print: the plan is fixed, so the word comes from here, not the store. */
  period: {
    yearly: "year",
    monthly: "month",
  },
  badge: {
    save: "Save {pct}",
  },
  cta: "Continue",
  fine: {
    billed: "{price}/{period}, billed today. Renews automatically until canceled in Settings.",
    renews: "Renews automatically until canceled in Settings.",
  },
  restore: "Restore",
  terms: "Terms",
  privacy: "Privacy",
  notice: {
    purchaseFailed: "That didn't go through. You haven't been charged. Try again.",
    restored: "Purchases restored.",
    restoreFailed: "Nothing to restore, or the App Store didn't answer. Try again.",
  },
} as const;

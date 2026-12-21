export default {
  close: "Close",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Turn every goal into real progress",
    goal: "Work on more than one goal",
    planning: "Keep your momentum going",
  },
  subtitle: {
    default: "Unlimited goals, unlimited planning days, and insights from your reflections.",
    goal: "The free plan focuses on one goal. Pro lets you pursue as many as you like.",
    planning: "You've used your free planning days. Pro keeps every day open.",
  },
  benefits: {
    goals: { title: "Unlimited goals", detail: "Build the business, learn the skill, get fit, all at once" },
    days: { title: "Unlimited planning days", detail: "Plan and reflect every day, with no limit" },
    insights: { title: "Weekly insights", detail: "See which tasks keep getting pushed, and why" },
    prompts: { title: "Your own prompts", detail: "Ask yourself the questions that matter to you" },
    ai: { title: "AI week summaries", detail: "Private and on your phone, nothing sent anywhere" },
  },
  art: {
    today: "Today",
    task1: "Ship the landing page",
    task2: "3 sales calls",
    task3: "Write tomorrow's plan",
    reflected: "Reflected",
    goal: "10 customers",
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

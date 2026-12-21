export default {
  close: "Stäng",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Gör varje mål till verkliga framsteg",
    goal: "Jobba mot fler än ett mål",
    planning: "Behåll farten",
    prompts: "Reflektera över det som är viktigt för dig",
    insights: "Se mönstren i din vecka",
  },
  subtitle: {
    default: "Obegränsat med mål, obegränsat med planeringsdagar och insikter från dina reflektioner.",
    goal: "Gratisversionen fokuserar på ett mål. Med Pro kan du jobba mot hur många du vill.",
    planning: "Du har använt dina gratis planeringsdagar. Med Pro är varje dag öppen.",
    defaultAi: "Obegränsat med mål och planeringsdagar, och en AI-coach som lär sig av dina reflektioner.",
    prompts: "Skriv dina egna kvällsfrågor och få obegränsat med mål och planeringsdagar.",
    insights: "Se vilka uppgifter som skjuts upp gång på gång och varför, med obegränsat med mål och planeringsdagar.",
  },
  spotlight: {
    ai: {
      label: "AI-veckocoach",
      example: "Sköt upp uppföljningssamtalen igen",
      caption: "Ser vilka misstag du gör om och om igen. Privat, på din iPhone.",
    },
    prompts: {
      label: "Egna reflektionsfrågor",
      example: "Vad tog min energi i dag?",
      caption: "Ställ dig själv frågorna som betyder något för dig, varje kväll.",
    },
  },
  benefits: {
    goals: { title: "Obegränsat med mål", detail: "Bygg ett företag, lär dig något, kom i form, allt på en gång" },
    days: { title: "Obegränsad planering", detail: "Planera och reflektera varje dag, utan gräns" },
    insights: { title: "Veckoinsikter", detail: "Se vilka uppgifter som skjuts upp gång på gång, och varför" },
    prompts: { title: "Egna reflektionsfrågor", detail: "Ställ dig själv frågorna som betyder något för dig" },
    ai: { title: "AI-veckocoach", detail: "Privata och på din telefon, inget skickas någonstans" },
  },
  trust: "Privat · Inget konto · Avsluta när du vill",
  plansLabel: "Abonnemang",
  plan: {
    yearly: "Årsvis",
    monthly: "Månadsvis",
    perMonth: "{price} / mån",
    price: "{price} / {period}",
    yearlyCaption: "Faktureras årsvis",
    monthlyCaption: "Faktureras månadsvis",
  },
  period: {
    yearly: "år",
    monthly: "mån",
  },
  badge: {
    save: "Spara {pct}",
  },
  cta: "Fortsätt",
  fine: {
    billed: "{price}/{period}, debiteras idag. Förnyas automatiskt tills du avslutar i Inställningar.",
    renews: "Förnyas automatiskt tills du avslutar i Inställningar.",
  },
  restore: "Återställ",
  terms: "Villkor",
  privacy: "Integritet",
  notice: {
    purchaseFailed: "Det gick inte igenom. Du har inte debiterats. Försök igen.",
    restored: "Köpen har återställts.",
    restoreFailed: "Inget att återställa, eller så svarade inte App Store. Försök igen.",
  },
} as const;

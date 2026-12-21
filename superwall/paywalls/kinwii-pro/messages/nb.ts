export default {
  close: "Lukk",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Gjør hvert mål til ekte fremgang",
    goal: "Jobb mot mer enn ett mål",
    planning: "Hold farten oppe",
    prompts: "Reflekter over det som betyr noe for deg",
    insights: "Se mønstrene i uka di",
  },
  subtitle: {
    default: "Ubegrensede mål, ubegrensede planleggingsdager og innsikt fra refleksjonene dine.",
    goal: "Gratisversjonen fokuserer på ett mål. Med Pro kan du jobbe mot så mange du vil.",
    planning: "Du har brukt opp de gratis planleggingsdagene. Med Pro er hver dag åpen.",
    defaultAi: "Ubegrensede mål og planleggingsdager, og en AI-coach som lærer av refleksjonene dine.",
    prompts: "Skriv dine egne kveldsspørsmål, og få ubegrensede mål og planleggingsdager.",
    insights: "Se hvilke oppgaver som stadig blir utsatt, og hvorfor – med ubegrensede mål og planleggingsdager.",
  },
  spotlight: {
    ai: {
      label: "AI-ukecoach",
      example: "Utsatte oppfølgingssamtalene igjen",
      caption: "Oppdager feilene du stadig gjentar. Privat, på iPhonen din.",
    },
    prompts: {
      label: "Egne refleksjonsspørsmål",
      example: "Hva tappet meg for energi i dag?",
      caption: "Still deg selv spørsmålene som betyr noe for deg, hver kveld.",
    },
  },
  benefits: {
    goals: { title: "Ubegrensede mål", detail: "Bygg en bedrift, lær noe nytt, kom i form, alt på én gang" },
    days: { title: "Ubegrenset planlegging", detail: "Planlegg og reflekter hver dag, uten grense" },
    insights: { title: "Ukentlig innsikt", detail: "Se hvilke oppgaver som stadig blir utsatt, og hvorfor" },
    prompts: { title: "Egne refleksjonsspørsmål", detail: "Still deg selv spørsmålene som betyr noe for deg" },
    ai: { title: "AI-ukecoach", detail: "Private og på telefonen din, ingenting sendes" },
  },
  trust: "Privat · Ingen konto · Avslutt når som helst",
  plansLabel: "Abonnementer",
  plan: {
    yearly: "Årlig",
    monthly: "Månedlig",
    perMonth: "{price} / md.",
    price: "{price} / {period}",
    yearlyCaption: "Faktureres årlig",
    monthlyCaption: "Faktureres månedlig",
  },
  period: {
    yearly: "år",
    monthly: "md.",
  },
  badge: {
    save: "Spar {pct}",
  },
  cta: "Fortsett",
  fine: {
    billed: "{price}/{period}, belastes i dag. Fornyes automatisk til du avslutter i Innstillinger.",
    renews: "Fornyes automatisk til du avslutter i Innstillinger.",
  },
  restore: "Gjenopprett",
  terms: "Vilkår",
  privacy: "Personvern",
  notice: {
    purchaseFailed: "Det gikk ikke gjennom. Du er ikke belastet. Prøv igjen.",
    restored: "Kjøp gjenopprettet.",
    restoreFailed: "Ingenting å gjenopprette, eller App Store svarte ikke. Prøv igjen.",
  },
} as const;

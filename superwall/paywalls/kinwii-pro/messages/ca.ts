export default {
  close: "Tanca",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Converteix cada objectiu en progrés real",
    goal: "Treballa en més d'un objectiu",
    planning: "Mantén l'impuls",
    prompts: "Reflexiona sobre el que t'importa",
    insights: "Descobreix els patrons de la teva setmana",
  },
  subtitle: {
    default: "Objectius il·limitats, dies de planificació il·limitats i aprenentatges de les teves reflexions.",
    goal: "El pla gratuït se centra en un objectiu. Amb Pro pots seguir-ne tants com vulguis.",
    planning: "Ja has fet servir els dies de planificació gratuïts. Amb Pro, cada dia queda obert.",
    defaultAi: "Objectius i dies de planificació il·limitats, i un coach d'IA que aprèn de les teves reflexions.",
    prompts: "Escriu les teves preguntes per al vespre, amb objectius i dies de planificació il·limitats.",
    insights: "Mira quines tasques s'ajornen sempre i per què, amb objectius i dies de planificació il·limitats.",
  },
  spotlight: {
    ai: {
      label: "Coach setmanal amb IA",
      example: "Vaig tornar a ajornar les trucades",
      caption: "Detecta els errors que sempre repeteixes. Privat, al teu iPhone.",
    },
    prompts: {
      label: "Les teves preguntes de reflexió",
      example: "Què m'ha tret energia avui?",
      caption: "Fes-te cada vespre les preguntes que t'importen.",
    },
  },
  benefits: {
    goals: { title: "Objectius il·limitats", detail: "Crear un negoci, aprendre, posar-te en forma, tot alhora" },
    days: { title: "Planificació il·limitada", detail: "Planifica i reflexiona cada dia, sense límit" },
    insights: { title: "Resum setmanal", detail: "Mira quines tasques s'ajornen sempre, i per què" },
    prompts: { title: "Preguntes de reflexió", detail: "Fes-te les preguntes que t'importen" },
    ai: { title: "Coach setmanal amb IA", detail: "Privats i al teu telèfon, no s'envia res" },
  },
  trust: "Privat · Sense compte · Cancel·la quan vulguis",
  plansLabel: "Plans",
  plan: {
    yearly: "Anual",
    monthly: "Mensual",
    perMonth: "{price} / mes",
    price: "{price} / {period}",
    yearlyCaption: "Pagament anual",
    monthlyCaption: "Pagament mensual",
  },
  period: {
    yearly: "any",
    monthly: "mes",
  },
  badge: {
    save: "Estalvia {pct}",
  },
  cta: "Continua",
  fine: {
    billed: "{price}/{period}, cobrat avui. Es renova automàticament fins que el cancel·lis a Configuració.",
    renews: "Es renova automàticament fins que el cancel·lis a Configuració.",
  },
  restore: "Restaura",
  terms: "Condicions",
  privacy: "Privadesa",
  notice: {
    purchaseFailed: "No s'ha pogut completar. No se t'ha cobrat res. Torna-ho a provar.",
    restored: "Compres restaurades.",
    restoreFailed: "No hi ha res a restaurar, o l'App Store no ha respost. Torna-ho a provar.",
  },
} as const;

export default {
  close: "Sulje",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Muuta jokainen tavoite todeksi edistykseksi",
    goal: "Työstä useampaa tavoitetta",
    planning: "Pidä vauhti yllä",
  },
  subtitle: {
    default: "Rajattomasti tavoitteita ja suunnittelupäiviä sekä oivalluksia pohdinnoistasi.",
    goal: "Ilmaisversiossa on yksi tavoite. Prolla voit tavoitella niin montaa kuin haluat.",
    planning: "Ilmaiset suunnittelupäiväsi on käytetty. Prolla jokainen päivä on auki.",
  },
  benefits: {
    goals: { title: "Rajattomasti tavoitteita", detail: "Yritys, uusi taito ja kunto, kaikki samaan aikaan" },
    days: { title: "Rajaton suunnittelu", detail: "Suunnittele ja pohdi joka päivä, ilman rajaa" },
    insights: { title: "Viikon oivallukset", detail: "Näe, mitkä tehtävät siirtyvät aina, ja miksi" },
    prompts: { title: "Omat kysymykset", detail: "Kysy itseltäsi sitä, mikä sinulle on tärkeää" },
    ai: { title: "Tekoälyn viikkokoosteet", detail: "Yksityisiä ja puhelimessasi, mitään ei lähetetä" },
  },
  art: {
    today: "Tänään",
    task1: "Julkaise sivusto",
    task2: "3 myyntipuhelua",
    task3: "Huomisen suunnitelma",
    reflected: "Pohdittu",
    goal: "10 asiakasta",
  },
  trust: "Yksityinen · Ei tiliä · Peru milloin vain",
  plansLabel: "Tilaukset",
  plan: {
    yearly: "Vuosi",
    monthly: "Kuukausi",
    perMonth: "{price} / kk",
    price: "{price} / {period}",
    yearlyCaption: "Laskutus vuosittain",
    monthlyCaption: "Laskutus kuukausittain",
  },
  period: {
    yearly: "vuosi",
    monthly: "kk",
  },
  badge: {
    save: "Säästä {pct}",
  },
  cta: "Jatka",
  fine: {
    billed: "{price}/{period}, veloitetaan tänään. Uusiutuu automaattisesti, kunnes perut sen Asetuksissa.",
    renews: "Uusiutuu automaattisesti, kunnes perut sen Asetuksissa.",
  },
  restore: "Palauta",
  terms: "Ehdot",
  privacy: "Tietosuoja",
  notice: {
    purchaseFailed: "Osto ei onnistunut. Sinulta ei veloitettu mitään. Yritä uudelleen.",
    restored: "Ostot palautettu.",
    restoreFailed: "Ei palautettavaa, tai App Store ei vastannut. Yritä uudelleen.",
  },
} as const;

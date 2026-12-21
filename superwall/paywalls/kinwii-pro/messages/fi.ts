export default {
  close: "Sulje",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Muuta jokainen tavoite todeksi edistykseksi",
    goal: "Työstä useampaa tavoitetta",
    planning: "Pidä vauhti yllä",
    prompts: "Pohdi sitä, mikä on sinulle tärkeää",
    insights: "Näe viikkosi toistuvat kuviot",
  },
  subtitle: {
    default: "Rajattomasti tavoitteita ja suunnittelupäiviä sekä oivalluksia pohdinnoistasi.",
    goal: "Ilmaisversiossa on yksi tavoite. Prolla voit tavoitella niin montaa kuin haluat.",
    planning: "Ilmaiset suunnittelupäiväsi on käytetty. Prolla jokainen päivä on auki.",
    defaultAi: "Rajattomasti tavoitteita ja suunnittelupäiviä sekä tekoälyvalmentaja, joka oppii pohdinnoistasi.",
    prompts: "Kirjoita omat iltakysymyksesi ja pidä kaikki tavoitteet ja suunnittelupäivät auki.",
    insights: "Näe, mitkä tehtävät siirtyvät yhä uudelleen ja miksi. Kaikki tavoitteet ja suunnittelupäivät auki.",
  },
  spotlight: {
    ai: {
      label: "Viikon tekoälyvalmentaja",
      example: "Lykkäsin taas seurantapuhelut",
      caption: "Huomaa virheet, joita toistat. Yksityinen, iPhonessasi.",
    },
    prompts: {
      label: "Omat pohdintakysymyksesi",
      example: "Mikä vei energiani tänään?",
      caption: "Kysy itseltäsi joka ilta kysymykset, jotka ovat sinulle tärkeitä.",
    },
  },
  benefits: {
    goals: { title: "Rajattomasti tavoitteita", detail: "Yritys, uusi taito ja kunto, kaikki samaan aikaan" },
    days: { title: "Rajaton suunnittelu", detail: "Suunnittele ja pohdi joka päivä, ilman rajaa" },
    insights: { title: "Viikon oivallukset", detail: "Näe, mitkä tehtävät siirtyvät aina, ja miksi" },
    prompts: { title: "Omat pohdintakysymykset", detail: "Kysy itseltäsi sitä, mikä sinulle on tärkeää" },
    ai: { title: "Viikon tekoälyvalmentaja", detail: "Yksityisiä ja puhelimessasi, mitään ei lähetetä" },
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

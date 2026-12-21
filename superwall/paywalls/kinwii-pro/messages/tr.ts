export default {
  close: "Kapat",
  eyebrow: "Kinwii Pro",
  title: {
    default: "Her hedefi gerçek ilerlemeye dönüştür",
    goal: "Birden fazla hedef üzerinde çalış",
    planning: "İvmeni koru",
    prompts: "Senin için önemli olanı düşün",
    insights: "Haftandaki örüntüleri gör",
  },
  subtitle: {
    default: "Sınırsız hedef, sınırsız planlama günü ve düşüncelerinden çıkan içgörüler.",
    goal: "Ücretsiz sürüm tek bir hedefe odaklanır. Pro ile istediğin kadar hedef izleyebilirsin.",
    planning: "Ücretsiz planlama günlerin bitti. Pro ile her gün açık kalır.",
    defaultAi: "Sınırsız hedef ve planlama günü, ayrıca düşüncelerinden öğrenen bir yapay zekâ koçu.",
    prompts: "Kendi akşam sorularını yaz; tüm hedeflerin ve planlama günlerin açık kalsın.",
    insights: "Hangi görevlerin sürekli ertelendiğini ve nedenini gör; tüm hedeflerin ve planlama günlerin açık kalsın.",
  },
  spotlight: {
    ai: {
      label: "Haftalık yapay zekâ koçu",
      example: "Takip aramalarını yine erteledim",
      caption: "Tekrarladığın hataları fark eder. Gizli, iPhone'unda.",
    },
    prompts: {
      label: "Kendi değerlendirme soruların",
      example: "Bugün enerjimi ne tüketti?",
      caption: "Her akşam kendine senin için önemli olan soruları sor.",
    },
  },
  benefits: {
    goals: { title: "Sınırsız hedef", detail: "İş kurmak, bir beceri öğrenmek, forma girmek, hepsi bir arada" },
    days: { title: "Sınırsız planlama", detail: "Her gün planla ve değerlendir, sınır yok" },
    insights: { title: "Haftalık içgörüler", detail: "Hangi görevlerin sürekli ertelendiğini ve nedenini gör" },
    prompts: { title: "Özel değerlendirme soruları", detail: "Kendine senin için önemli olan soruları sor" },
    ai: { title: "Haftalık yapay zekâ koçu", detail: "Gizli ve telefonunda, hiçbir yere gönderilmez" },
  },
  trust: "Gizli · Hesap yok · İstediğin zaman iptal et",
  plansLabel: "Planlar",
  plan: {
    yearly: "Yıllık",
    monthly: "Aylık",
    perMonth: "{price} / ay",
    price: "{price} / {period}",
    yearlyCaption: "Yıllık ödeme",
    monthlyCaption: "Aylık ödeme",
  },
  period: {
    yearly: "yıl",
    monthly: "ay",
  },
  badge: {
    save: "{pct} tasarruf",
  },
  cta: "Devam",
  fine: {
    billed: "{price}/{period}, bugün tahsil edilir. Ayarlar'dan iptal edene kadar otomatik yenilenir.",
    renews: "Ayarlar'dan iptal edene kadar otomatik yenilenir.",
  },
  restore: "Geri yükle",
  terms: "Koşullar",
  privacy: "Gizlilik",
  notice: {
    purchaseFailed: "İşlem tamamlanmadı. Ücret alınmadı. Tekrar dene.",
    restored: "Satın alımlar geri yüklendi.",
    restoreFailed: "Geri yüklenecek bir şey yok ya da App Store yanıt vermedi. Tekrar dene.",
  },
} as const;

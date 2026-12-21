export default {
  close: "閉じる",
  eyebrow: "Kinwii Pro",
  title: {
    default: "すべての目標を、確かな前進に",
    goal: "複数の目標に取り組もう",
    planning: "この勢いを止めずに",
    prompts: "自分にとって大切なことを振り返る",
    insights: "1週間のパターンが見えてくる",
  },
  subtitle: {
    default: "目標も計画日数も無制限。振り返りから気づきも得られます。",
    goal: "無料プランは目標1つまで。Proなら好きなだけ目標を追えます。",
    planning: "無料の計画日数を使い切りました。Proなら毎日計画できます。",
    defaultAi: "目標も計画日数も無制限。振り返りから学ぶAIコーチも使えます。",
    prompts: "夜の質問を自分で作れます。目標も計画日数も無制限です。",
    insights: "どのタスクがなぜ先送りされるのかがわかります。目標も計画日数も無制限です。",
  },
  spotlight: {
    ai: {
      label: "AI週次コーチ",
      example: "フォローアップの電話をまた先送り",
      caption: "繰り返しているミスに気づかせてくれます。iPhoneの中だけで、プライベートに。",
    },
    prompts: {
      label: "自分だけの振り返りの質問",
      example: "今日、何にエネルギーを奪われた？",
      caption: "大切な問いを、毎晩自分に投げかけましょう。",
    },
  },
  benefits: {
    goals: { title: "目標は無制限", detail: "起業も学びも体づくりも、すべて同時に" },
    days: { title: "計画日数は無制限", detail: "毎日、制限なく計画と振り返りを" },
    insights: { title: "週ごとの気づき", detail: "先送りが続くタスクとその理由がわかる" },
    prompts: { title: "自分だけの振り返りの質問", detail: "自分にとって大切な問いを立てる" },
    ai: { title: "AI週次コーチ", detail: "端末内で完結、どこにも送信されません" },
  },
  trust: "プライバシー重視 · アカウント不要 · いつでも解約可",
  plansLabel: "プラン",
  plan: {
    yearly: "年額",
    monthly: "月額",
    perMonth: "{price}/月",
    price: "{price}/{period}",
    yearlyCaption: "年払い",
    monthlyCaption: "月払い",
  },
  period: {
    yearly: "年",
    monthly: "月",
  },
  badge: {
    save: "{pct}お得",
  },
  cta: "続ける",
  fine: {
    billed: "{price}/{period}、本日請求。「設定」で解約するまで自動更新されます。",
    renews: "「設定」で解約するまで自動更新されます。",
  },
  restore: "復元",
  terms: "利用規約",
  privacy: "プライバシー",
  notice: {
    purchaseFailed: "購入できませんでした。請求はされていません。もう一度お試しください。",
    restored: "購入を復元しました。",
    restoreFailed: "復元する購入がないか、App Storeから応答がありません。もう一度お試しください。",
  },
} as const;

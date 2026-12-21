export default {
  close: "关闭",
  eyebrow: "Kinwii Pro",
  title: {
    default: "让每个目标都真正向前推进",
    goal: "同时推进多个目标",
    planning: "保持你的节奏",
    prompts: "反思对你真正重要的事",
    insights: "看清你这一周的规律",
  },
  subtitle: {
    default: "无限目标、无限规划天数，并从你的反思中获得洞察。",
    goal: "免费版专注于一个目标。升级 Pro，想追几个就追几个。",
    planning: "免费规划天数已用完。升级 Pro，每天都能继续规划。",
    defaultAi: "无限目标和规划天数，还有一位从你的反思中学习的 AI 教练。",
    prompts: "自己写晚间反思问题，所有目标和规划天数也都不受限制。",
    insights: "看清哪些任务一再拖延及其原因，所有目标和规划天数也都不受限制。",
  },
  spotlight: {
    ai: {
      label: "AI 每周教练",
      example: "又把跟进电话往后推了",
      caption: "帮你发现反复犯的失误。私密，只在你的 iPhone 上。",
    },
    prompts: {
      label: "自定义反思问题",
      example: "今天是什么消耗了我的精力？",
      caption: "每晚，问自己真正在意的问题。",
    },
  },
  benefits: {
    goals: { title: "无限目标", detail: "创业、学技能、健身，同时进行" },
    days: { title: "无限规划天数", detail: "每天规划和反思，不设上限" },
    insights: { title: "每周洞察", detail: "看清哪些任务一再拖延，以及原因" },
    prompts: { title: "自定义反思问题", detail: "问自己真正在意的问题" },
    ai: { title: "AI 每周教练", detail: "仅在手机上处理，不发送到任何地方" },
  },
  trust: "注重隐私 · 无需账户 · 随时取消",
  plansLabel: "方案",
  plan: {
    yearly: "按年",
    monthly: "按月",
    perMonth: "{price}/月",
    price: "{price}/{period}",
    yearlyCaption: "按年付费",
    monthlyCaption: "按月付费",
  },
  period: {
    yearly: "年",
    monthly: "月",
  },
  badge: {
    save: "省 {pct}",
  },
  cta: "继续",
  fine: {
    billed: "{price}/{period}，今日扣费。自动续订，可随时在“设置”中取消。",
    renews: "自动续订，可随时在“设置”中取消。",
  },
  restore: "恢复购买",
  terms: "条款",
  privacy: "隐私",
  notice: {
    purchaseFailed: "购买未完成，未产生扣费。请重试。",
    restored: "已恢复购买。",
    restoreFailed: "没有可恢复的购买，或 App Store 未响应。请重试。",
  },
} as const;

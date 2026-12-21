export default {
  close: "닫기",
  eyebrow: "Kinwii Pro",
  title: {
    default: "모든 목표를 진짜 성과로",
    goal: "여러 목표를 함께 진행하세요",
    planning: "이 흐름을 이어가세요",
    prompts: "나에게 중요한 것을 돌아보세요",
    insights: "한 주의 패턴을 확인하세요",
  },
  subtitle: {
    default: "목표와 계획일 무제한, 회고에서 얻는 인사이트까지.",
    goal: "무료 플랜은 목표 하나에 집중해요. Pro에서는 원하는 만큼 목표를 세울 수 있어요.",
    planning: "무료 계획일을 모두 사용했어요. Pro에서는 매일 계획할 수 있어요.",
    defaultAi: "목표와 계획일 무제한, 회고에서 배우는 AI 코치까지.",
    prompts: "저녁 질문을 직접 만들고, 모든 목표와 계획일을 제한 없이 사용하세요.",
    insights: "어떤 일이 왜 자꾸 미뤄지는지 확인하고, 모든 목표와 계획일을 제한 없이 사용하세요.",
  },
  spotlight: {
    ai: {
      label: "AI 주간 코치",
      example: "후속 통화를 또 미뤘어요",
      caption: "자꾸 반복하는 실수를 찾아줘요. iPhone 안에서만, 비공개로.",
    },
    prompts: {
      label: "나만의 회고 질문",
      example: "오늘 내 에너지를 빼앗은 건 뭐였지?",
      caption: "매일 저녁, 나에게 중요한 질문을 스스로에게 던지세요.",
    },
  },
  benefits: {
    goals: { title: "무제한 목표", detail: "창업, 새 기술, 운동을 한꺼번에" },
    days: { title: "무제한 계획일", detail: "매일 제한 없이 계획하고 회고하세요" },
    insights: { title: "주간 인사이트", detail: "자꾸 미뤄지는 일과 그 이유를 확인하세요" },
    prompts: { title: "나만의 회고 질문", detail: "나에게 중요한 질문을 스스로에게 던지세요" },
    ai: { title: "AI 주간 코치", detail: "기기 안에서만 처리, 어디에도 전송되지 않아요" },
  },
  trust: "개인정보 보호 · 계정 불필요 · 언제든 해지",
  plansLabel: "요금제",
  plan: {
    yearly: "연간",
    monthly: "월간",
    perMonth: "월 {price}",
    price: "{price} / {period}",
    yearlyCaption: "매년 결제",
    monthlyCaption: "매월 결제",
  },
  period: {
    yearly: "년",
    monthly: "월",
  },
  badge: {
    save: "{pct} 할인",
  },
  cta: "계속",
  fine: {
    billed: "{price}/{period}, 오늘 결제됩니다. 설정에서 해지할 때까지 자동 갱신됩니다.",
    renews: "설정에서 해지할 때까지 자동 갱신됩니다.",
  },
  restore: "복원",
  terms: "이용약관",
  privacy: "개인정보",
  notice: {
    purchaseFailed: "결제가 완료되지 않았어요. 요금은 청구되지 않았어요. 다시 시도해 주세요.",
    restored: "구입 항목을 복원했어요.",
    restoreFailed: "복원할 항목이 없거나 App Store가 응답하지 않았어요. 다시 시도해 주세요.",
  },
} as const;

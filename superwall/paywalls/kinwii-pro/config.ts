import { definePaywall } from "superwall/config";

export default definePaywall({
  name: "Kinwii Pro · Yearly + Monthly (code)",
  platforms: ["ios", "android"],
  products: {
    // Android: subscription:base plan:offer. sw-none keeps the Play trial offer off, as on iOS,
    // so "billed today" stays true.
    yearly: { ios: "kinwii_pro_yearly", android: "kinwii_pro_yearly:kinwii-pro-yearly:sw-none" },
    monthly: { ios: "kinwii_pro_monthly", android: "kinwii_pro_monthly:kinwii-pro-monthly:sw-none" },
  },
  /** Kinwii is light-only; the same white shows when an iOS scroll rubber-bands. */
  background: "#FFFFFF",
  /** The green hero runs under the status bar; its close button reads the safe area. */
  insets: { top: "none" },
});

import { definePaywall } from "superwall/config";

export default definePaywall({
  name: "Kinwii Pro · Yearly + Monthly (code)",
  platforms: ["ios"],
  products: {
    yearly: "kinwii_pro_yearly",
    monthly: "kinwii_pro_monthly",
  },
  /** Kinwii is light-only; the same white shows when an iOS scroll rubber-bands. */
  background: "#FFFFFF",
  /** The green hero runs under the status bar; its close button reads the safe area. */
  insets: { top: "none" },
});

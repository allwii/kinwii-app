import Flutter
import StoreKit
import SwiftUI
import UIKit

#if canImport(FoundationModels)
import FoundationModels
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KinwiiAI") {
      KinwiiAIPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KinwiiStore") {
      KinwiiStorePlugin.register(with: registrar)
    }
  }
}

/// On-device AI bridge for Flutter (`kinwii/ai` channel).
///
/// Methods:
/// - `availability` → "available" | "deviceNotEligible" |
///   "appleIntelligenceNotEnabled" | "modelNotReady" | "unsupported"
/// - `generate` {job, instructions, prompt} → [{kind, text}]
///   jobs: "priorities", "sort", "task", "week". Each job has its own typed
///   output (guided generation), which gives the small model much better
///   results than one generic list.
///
/// Uses Apple's Foundation Models framework (iOS 26+). Everything runs on
/// the device.
class KinwiiAIPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "kinwii/ai", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(KinwiiAIPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "availability":
      result(Self.availability())
    case "generate":
      guard
        let args = call.arguments as? [String: Any],
        let job = args["job"] as? String,
        let instructions = args["instructions"] as? String,
        let prompt = args["prompt"] as? String
      else {
        result(FlutterError(code: "bad_args", message: "job, instructions and prompt required", details: nil))
        return
      }
      #if canImport(FoundationModels)
      if #available(iOS 26.0, *) {
        Task {
          do {
            let items = try await KinwiiGenerator.generate(job: job, instructions: instructions, prompt: prompt)
            await MainActor.run { result(items) }
          } catch {
            await MainActor.run {
              // String(reflecting:) names the GenerationError case (e.g. guardrailViolation),
              // which localizedDescription hides behind "error -1".
              result(FlutterError(code: "generation_failed", message: String(reflecting: error), details: nil))
            }
          }
        }
        return
      }
      #endif
      result(FlutterError(code: "unavailable", message: "On-device AI is not available", details: nil))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  static func availability() -> String {
    #if canImport(FoundationModels)
    if #available(iOS 26.0, *) {
      switch SystemLanguageModel.default.availability {
      case .available:
        return "available"
      case .unavailable(let reason):
        switch reason {
        case .deviceNotEligible: return "deviceNotEligible"
        case .appleIntelligenceNotEnabled: return "appleIntelligenceNotEnabled"
        case .modelNotReady: return "modelNotReady"
        @unknown default: return "unsupported"
        }
      @unknown default:
        return "unsupported"
      }
    }
    #endif
    return "unsupported"
  }
}

#if canImport(FoundationModels)
@available(iOS 26.0, *)
@Generable
struct PriorityDraft {
  @Guide(description: "This week's priorities: concrete outcomes finishable within one week, each under 8 words, starting with a verb", .maximumCount(3))
  var priorities: [String]
}

@available(iOS 26.0, *)
@Generable
struct SortedJournal {
  @Guide(description: "Insights the person gained: what they found out, what someone told them, what they realised. Not things that went wrong.", .maximumCount(3))
  var learnings: [String]
  @Guide(description: "Things that went wrong or that the person did poorly or wasted time on", .maximumCount(3))
  var mistakes: [String]
  @Guide(description: "Things the person says they will do differently next time", .maximumCount(3))
  var improvements: [String]
  @Guide(description: "Decisions the person made or committed to today, each with what they chose", .maximumCount(2))
  var decisions: [String]
}

@available(iOS 26.0, *)
@Generable
struct TaskDraft {
  @Guide(description: "One concrete task for tomorrow, under 8 words, starting with a verb")
  var task: String
}

@available(iOS 26.0, *)
@Generable
struct WeekInsight {
  // Generated in order: listing repeats first makes the model look for them.
  @Guide(description: "Problems that show up in two or more journal entries (the same mistake made again), one short sentence each. Empty if nothing repeats.", .maximumCount(2))
  var repeatedProblems: [String]
  @Guide(description: "2-3 calm, honest sentences on how the week went and what to focus on next week")
  var summary: String
}

@available(iOS 26.0, *)
enum KinwiiGenerator {
  static func generate(job: String, instructions: String, prompt: String) async throws -> [[String: String]] {
    let session = LanguageModelSession(instructions: instructions)
    func items(_ kind: String, _ texts: [String]) -> [[String: String]] {
      texts.map { ["kind": kind, "text": $0] }
    }
    switch job {
    case "priorities":
      let r = try await session.respond(to: prompt, generating: PriorityDraft.self)
      return items("priority", r.content.priorities)
    case "sort":
      let r = try await session.respond(to: prompt, generating: SortedJournal.self)
      return items("learning", r.content.learnings) + items("mistake", r.content.mistakes)
        + items("improvement", r.content.improvements) + items("decision", r.content.decisions)
    case "task":
      let r = try await session.respond(to: prompt, generating: TaskDraft.self)
      return items("task", [r.content.task])
    case "week":
      let r = try await session.respond(to: prompt, generating: WeekInsight.self)
      return items("summary", [r.content.summary]) + items("repeat", r.content.repeatedProblems)
    default:
      throw NSError(domain: "KinwiiAI", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unknown job \(job)"])
    }
  }
}
#endif

// MARK: - Store

/// StoreKit, read directly (`kinwii/store` channel), as ScanMojo does. Superwall
/// shows the paywalls and makes their purchases; this tells Settings which plan
/// it is, shows Apple's own subscription sheet when Superwall can't show a
/// paywall, and redeems offer codes.
///
/// Methods:
/// - `currentEntitlement` → {productId, isTrial, expiresMs?, willRenew} or nil
/// - `presentStore` {productIds} → true once a plan is active
/// - `redeemCode`, `sync`
/// Calls Dart's `entitlementsChanged` on renewals, refunds and purchases.
class KinwiiStorePlugin: NSObject, FlutterPlugin {
  private let channel: FlutterMethodChannel
  private var updates: Task<Void, Never>?

  init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
    // Only observes: Superwall, or the store sheet below, finishes transactions.
    updates = Task { [weak self] in
      for await _ in StoreKit.Transaction.updates {
        await MainActor.run { self?.channel.invokeMethod("entitlementsChanged", arguments: nil) }
      }
    }
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "kinwii/store", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(KinwiiStorePlugin(channel: channel), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "currentEntitlement":
      Task {
        let entitlement = await Self.currentEntitlement()
        await MainActor.run { result(entitlement) }
      }
    case "presentStore":
      let ids = (call.arguments as? [String: Any])?["productIds"] as? [String] ?? []
      Task { @MainActor in
        guard #available(iOS 17.0, *), let top = Self.topViewController() else {
          result(FlutterError(code: "unavailable", message: "The App Store sheet needs iOS 17", details: nil))
          return
        }
        var finished = false
        let finish: () -> Void = {
          guard !finished else { return }
          finished = true
          Task {
            let active = await Self.currentEntitlement() != nil
            await MainActor.run { result(active) }
          }
        }
        let host = UIHostingController(rootView: KinwiiStoreSheet(productIds: ids, onDone: {
          top.presentedViewController?.dismiss(animated: true) { finish() }
        }))
        host.presentationController?.delegate = SheetDismissal.shared
        SheetDismissal.shared.onDismiss = finish
        top.present(host, animated: true)
      }
    case "redeemCode":
      Task { @MainActor in
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
          result(nil)
          return
        }
        try? await AppStore.presentOfferCodeRedeemSheet(in: scene)
        result(nil)
      }
    case "sync":
      Task {
        try? await AppStore.sync()
        await MainActor.run { result(nil) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The active Pro subscription on this Apple Account, newest first.
  static func currentEntitlement() async -> [String: Any]? {
    var best: StoreKit.Transaction?
    for await verification in StoreKit.Transaction.currentEntitlements {
      guard case .verified(let transaction) = verification,
            transaction.productID.hasPrefix("kinwii_pro"),
            transaction.revocationDate == nil else { continue }
      if best == nil || (transaction.expirationDate ?? .distantFuture) > (best!.expirationDate ?? .distantFuture) {
        best = transaction
      }
    }
    guard let transaction = best else { return nil }
    var info: [String: Any] = [
      "productId": transaction.productID,
      "isTrial": isFreeTrial(transaction),
      "willRenew": await willRenew(transaction),
    ]
    if let expires = transaction.expirationDate {
      info["expiresMs"] = Int(expires.timeIntervalSince1970 * 1000)
    }
    return info
  }

  private static func isFreeTrial(_ transaction: StoreKit.Transaction) -> Bool {
    if #available(iOS 17.2, *) {
      return transaction.offer?.type == .introductory && transaction.offer?.paymentMode == .freeTrial
    }
    return transaction.offerType == .introductory
  }

  private static func willRenew(_ transaction: StoreKit.Transaction) async -> Bool {
    guard let product = try? await Product.products(for: [transaction.productID]).first,
          let statuses = try? await product.subscription?.status else { return true }
    for status in statuses {
      guard case .verified(let renewal) = status.renewalInfo,
            case .verified(let current) = status.transaction,
            current.originalID == transaction.originalID else { continue }
      return renewal.willAutoRenew
    }
    return true
  }

  @MainActor
  static func topViewController() -> UIViewController? {
    let scene = UIApplication.shared.connectedScenes.first { $0.activationState == .foregroundActive } as? UIWindowScene
    var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}

/// Finishes the store request when the sheet is swiped away.
final class SheetDismissal: NSObject, UIAdaptivePresentationControllerDelegate {
  static let shared = SheetDismissal()
  var onDismiss: (() -> Void)?
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    onDismiss?()
    onDismiss = nil
  }
}

/// Apple's subscription sheet, for when Superwall can't show its paywall.
@available(iOS 17.0, *)
struct KinwiiStoreSheet: View {
  let productIds: [String]
  let onDone: () -> Void

  var body: some View {
    SubscriptionStoreView(productIDs: productIds) {
      VStack(alignment: .leading, spacing: 8) {
        Text("KINWII PRO")
          .font(.caption.weight(.heavy))
          .tracking(1.4)
          .foregroundStyle(Color(red: 0.85, green: 0.98, blue: 0.62))
        Text("Turn every goal into real progress")
          .font(.title.bold())
          .foregroundStyle(.white)
        Text("More goals, unlimited planning days, and insights from your reflections.")
          .foregroundStyle(.white.opacity(0.85))
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(24)
      .background(
        LinearGradient(colors: [Color(red: 0.31, green: 0.62, blue: 0.18), Color(red: 0.09, green: 0.26, blue: 0.18)],
                       startPoint: .topLeading, endPoint: .bottomTrailing),
        in: RoundedRectangle(cornerRadius: 24, style: .continuous))
      .padding(.horizontal)
      .padding(.top, 28)
    }
    .subscriptionStoreControlStyle(.picker)
    .storeButton(.visible, for: .restorePurchases)
    .storeButton(.visible, for: .cancellation)
    .subscriptionStorePolicyDestination(url: URL(string: "https://kinwii.com/terms")!, for: .termsOfService)
    .subscriptionStorePolicyDestination(url: URL(string: "https://kinwii.com/privacy")!, for: .privacyPolicy)
    .onInAppPurchaseCompletion { _, result in
      if case .success(.success(.verified(let transaction))) = result {
        await transaction.finish()
        onDone()
      }
    }
  }
}

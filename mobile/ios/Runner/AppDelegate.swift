import Flutter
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
        + items("improvement", r.content.improvements)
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

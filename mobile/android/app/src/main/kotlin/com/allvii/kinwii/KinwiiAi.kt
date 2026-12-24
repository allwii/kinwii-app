package com.allvii.kinwii

import android.util.Log
import com.google.mlkit.genai.common.FeatureStatus
import com.google.mlkit.genai.prompt.Generation
import com.google.mlkit.genai.prompt.GenerativeModel
import com.google.mlkit.genai.prompt.SystemInstruction
import com.google.mlkit.genai.prompt.TextPart
import com.google.mlkit.genai.prompt.generateContentRequest
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject

/**
 * On-device AI bridge for Flutter (`kinwii/ai` channel), the Android side of
 * KinwiiAIPlugin in ios/Runner/AppDelegate.swift.
 *
 * Methods:
 * - `availability` → "available" | "modelNotReady" | "unsupported"
 * - `generate` {job, instructions, prompt} → [{kind, text}]
 *   jobs: "priorities", "sort", "task", "week", with the same outputs as iOS.
 *
 * Uses Gemini Nano through ML Kit's Prompt API (AICore). Everything runs on
 * the device: no network call carries the person's text. Any error goes back
 * as a FlutterError, and the Dart side then uses its templates.
 */
class KinwiiAi(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "kinwii/ai")
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val model: GenerativeModel by lazy { Generation.getClient() }
    private var downloadStarted = false

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "availability" -> scope.launch {
                val status = availability()
                Log.i("KinwiiAi", "availability: $status")
                result.success(status)
            }
            "generate" -> {
                val job = call.argument<String>("job")
                val instructions = call.argument<String>("instructions")
                val prompt = call.argument<String>("prompt")
                if (job == null || instructions == null || prompt == null) {
                    result.error("bad_args", "job, instructions and prompt required", null)
                    return
                }
                scope.launch {
                    try {
                        result.success(generate(job, instructions, prompt))
                    } catch (e: Exception) {
                        result.error("generation_failed", e.toString(), null)
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private suspend fun availability(): String = try {
        when (model.checkStatus()) {
            FeatureStatus.AVAILABLE -> "available"
            FeatureStatus.DOWNLOADABLE -> {
                startDownload()
                "modelNotReady"
            }
            FeatureStatus.DOWNLOADING -> "modelNotReady"
            else -> "unsupported"
        }
    } catch (e: Exception) {
        // No AICore, an unlocked bootloader, or the feature isn't set up yet.
        Log.i("KinwiiAi", "Gemini Nano unavailable: $e")
        "unsupported"
    }

    /** Fetches Gemini Nano (AICore downloads Google's model, not user data). Ready from the next launch. */
    private fun startDownload() {
        if (downloadStarted) return
        downloadStarted = true
        scope.launch {
            try {
                model.download().collect { }
            } catch (e: Exception) {
                downloadStarted = false
            }
        }
    }

    private suspend fun generate(job: String, instructions: String, prompt: String): List<Map<String, String>> {
        val spec = specs[job] ?: throw IllegalArgumentException("unknown job $job")
        val request = generateContentRequest(
            SystemInstruction("$instructions\n\n${spec.format}"),
            TextPart(prompt),
        ) {
            temperature = 0.3f
            maxOutputTokens = 512
        }
        val text = model.generateContent(request).candidates.firstOrNull()?.text
            ?: throw IllegalStateException("empty response")
        val json = parseObject(text)
        return spec.fields.flatMap { (key, kind) -> strings(json, key).map { mapOf("kind" to kind, "text" to it) } }
    }

    /** What to ask for and how each JSON field maps to an item kind, matching the iOS @Generable types. */
    private class Spec(val format: String, val fields: List<Pair<String, String>>)

    private val specs = mapOf(
        "priorities" to Spec(
            """Reply with only a JSON object: {"priorities": ["..."]}. Up to 3 priorities, each a concrete outcome finishable within one week, under 8 words, starting with a verb.""",
            listOf("priorities" to "priority"),
        ),
        "sort" to Spec(
            """Reply with only a JSON object: {"learnings": [], "mistakes": [], "improvements": [], "decisions": []}.
learnings (up to 3): insights the person gained: what they found out, what someone told them, what they realised. Not things that went wrong.
mistakes (up to 3): things that went wrong, or that the person did poorly or wasted time on.
improvements (up to 3): things the person says they will do differently next time.
decisions (up to 2): decisions the person made or committed to today, each with what they chose.
Leave a list empty when nothing fits.""",
            listOf("learnings" to "learning", "mistakes" to "mistake", "improvements" to "improvement", "decisions" to "decision"),
        ),
        "task" to Spec(
            """Reply with only a JSON object: {"task": "..."}. One concrete task for tomorrow, under 8 words, starting with a verb.""",
            listOf("task" to "task"),
        ),
        "week" to Spec(
            """Reply with only a JSON object: {"repeatedProblems": [], "summary": "..."}.
repeatedProblems (up to 2): problems that show up in two or more journal entries (the same mistake made again), one short sentence each. Empty if nothing repeats.
summary: 2-3 calm, honest sentences on how the week went and what to focus on next week.""",
            listOf("summary" to "summary", "repeatedProblems" to "repeat"),
        ),
    )

    /** The model may wrap the JSON in a code fence or add words around it: take the outermost object. */
    private fun parseObject(text: String): JSONObject {
        val start = text.indexOf('{')
        val end = text.lastIndexOf('}')
        if (start < 0 || end <= start) throw IllegalStateException("no JSON in response")
        return JSONObject(text.substring(start, end + 1))
    }

    /** A field as a list of non-empty strings, whether the model gave a string or an array. */
    private fun strings(json: JSONObject, key: String): List<String> {
        val value = json.opt(key) ?: return emptyList()
        val raw = when (value) {
            is JSONArray -> (0 until value.length()).map { value.opt(it) }
            else -> listOf(value)
        }
        return raw.filterIsInstance<String>().map { it.trim() }.filter { it.isNotEmpty() }
    }
}

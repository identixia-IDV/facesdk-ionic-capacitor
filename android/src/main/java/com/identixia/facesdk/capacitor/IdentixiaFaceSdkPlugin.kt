package com.identixia.facesdk.capacitor

import android.util.Base64
import androidx.activity.result.ActivityResult
import com.getcapacitor.JSArray
import com.getcapacitor.JSObject
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.ActivityCallback
import com.getcapacitor.annotation.CapacitorPlugin
import com.identixia.facesdk.FaceEngineHost
import com.identixia.facesdk.ui.flows.FaceFlowActivity
import org.json.JSONObject
import java.io.File
import java.util.concurrent.Executors

@CapacitorPlugin(name = "IdentixiaFaceSdk")
class IdentixiaFaceSdkPlugin : Plugin() {

    private val executor = Executors.newSingleThreadExecutor()
    private val host by lazy { FaceEngineHost(context.applicationContext) }

    @PluginMethod
    fun call(call: PluginCall) {
        val method = call.getString("method")
        if (method.isNullOrBlank()) {
            call.reject("method is required")
            return
        }
        val paramsObj = call.getObject("params") ?: JSObject()
        val args = jsoToMap(paramsObj)

        // A ready-made UI flow is an activity: Capacitor keeps the call alive and hands
        // the result back through @ActivityCallback, so it never touches the executor.
        if (method in FLOW_METHODS) {
            startFlow(method, args, call)
            return
        }

        executor.execute {
            try {
                when (val result = host.handle(method, args)) {
                    null -> call.resolve()
                    is String -> call.resolve(JSObject().put("value", result))
                    is Boolean -> call.resolve(JSObject().put("value", result))
                    is Number -> call.resolve(JSObject().put("value", result))
                    is Map<*, *> -> call.resolve(mapToJSObject(result))
                    is List<*> -> call.resolve(JSObject().put("value", JSArray(result)))
                    else -> call.resolve(JSObject().put("value", result.toString()))
                }
            } catch (t: Throwable) {
                call.reject(t.message ?: "Engine error", Exception(t))
            }
        }
    }

    // ---- ready-made native UI flows ---------------------------------------

    /**
     * Launch one of the SDK's ready-made flows. The Compose UI lives in facesdk-ui, so an
     * Ionic app shows exactly the screen the native sample shows.
     */
    private fun startFlow(method: String, args: Map<String, Any?>, call: PluginCall) {
        val flow = when (method) {
            "startLivenessFlow" -> FaceFlowActivity.FLOW_LIVENESS
            "startActiveLivenessFlow" -> FaceFlowActivity.FLOW_ACTIVE_LIVENESS
            "startVerificationFlow" -> FaceFlowActivity.FLOW_VERIFICATION
            else -> FaceFlowActivity.FLOW_CAPTURE
        }
        startActivityForResult(
            call,
            FaceFlowActivity.intent(context, flow, flowArgs(args)),
            "onFlowResult",
        )
    }

    @ActivityCallback
    private fun onFlowResult(call: PluginCall?, result: ActivityResult) {
        if (call == null) return
        val raw = result.data?.getStringExtra(FaceFlowActivity.EXTRA_OUTCOME)
        val payload = if (raw.isNullOrBlank()) {
            JSONObject().put("status", "cancelled").toString()
        } else {
            runCatching { inlineCapturedImage(raw) }.getOrDefault(raw)
        }
        call.resolve(JSObject().put("value", payload))
    }

    private fun flowArgs(args: Map<String, Any?>): String {
        val obj = JSONObject()
        args.forEach { (key, value) -> if (value != null) obj.put(key, value) }
        return obj.toString()
    }

    /**
     * The capture flow hands back a file path so a full-resolution frame never crosses a
     * Binder transaction. The web layer wants bytes, so swap it for base64 and drop the file.
     */
    private fun inlineCapturedImage(outcomeJson: String): String {
        val obj = JSONObject(outcomeJson)
        val value = obj.optJSONObject("value") ?: return outcomeJson
        val path = value.optString("imagePath", "")
        if (path.isBlank()) return outcomeJson
        val file = File(path)
        if (!file.exists()) return outcomeJson
        value.put("imageBase64", Base64.encodeToString(file.readBytes(), Base64.NO_WRAP))
        value.remove("imagePath")
        file.delete()
        return obj.put("value", value).toString()
    }

    private fun jsoToMap(obj: JSObject): Map<String, Any?> {
        val json = JSONObject(obj.toString())
        val out = mutableMapOf<String, Any?>()
        json.keys().forEach { key ->
            val v = json.opt(key)
            out[key] = when (v) {
                JSONObject.NULL -> null
                else -> v
            }
        }
        return out
    }

    private fun mapToJSObject(map: Map<*, *>): JSObject {
        val js = JSObject()
        map.forEach { (k, v) ->
            if (k != null) js.put(k.toString(), v)
        }
        return js
    }

    private companion object {
        val FLOW_METHODS = setOf(
            "startCaptureFlow",
            "startLivenessFlow",
            "startActiveLivenessFlow",
            "startVerificationFlow",
        )
    }
}

package com.identixia.facesdk.capacitor

import com.getcapacitor.JSArray
import com.getcapacitor.JSObject
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.CapacitorPlugin
import com.identixia.facesdk.FaceEngineHost
import org.json.JSONObject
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
}
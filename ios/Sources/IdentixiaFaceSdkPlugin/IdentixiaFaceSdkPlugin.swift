import Capacitor
import Foundation

@objc(IdentixiaFaceSdkPlugin)
public class IdentixiaFaceSdkPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "IdentixiaFaceSdkPlugin"
    public let jsName = "IdentixiaFaceSdk"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "call", returnType: CAPPluginReturnPromise),
    ]

    private let engine = IdentixiaFaceSdkEngine()
    private let queue = DispatchQueue(label: "com.identixia.facesdk.capacitor", qos: .userInitiated)

    @objc func call(_ call: CAPPluginCall) {
        guard let method = call.getString("method") else {
            call.reject("method is required")
            return
        }
        let params = call.getObject("params") ?? [:]
        queue.async {
            do {
                let out = try self.engine.invoke(method: method, arguments: params)
                if let map = out as? [String: Any] {
                    call.resolve(map)
                } else if let list = out as? [Any] {
                    call.resolve(["value": list])
                } else if out == nil {
                    call.resolve()
                } else {
                    call.resolve(["value": out])
                }
            } catch {
                call.reject(error.localizedDescription, nil, error)
            }
        }
    }
}
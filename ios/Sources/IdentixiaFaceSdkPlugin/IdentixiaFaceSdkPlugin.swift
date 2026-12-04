import Capacitor
import Foundation
import IdentixiaFaceUI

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

        // A ready-made UI flow is presented on the main actor and reports back later.
        if Self.flowMethods.contains(method) {
            Task { @MainActor in
                FaceFlowPresenter.present(
                    flow: Self.flowName(method),
                    argsJSON: Self.encodeArgs(params)
                ) { json in
                    call.resolve(["value": Self.inlineCapturedImage(json)])
                }
            }
            return
        }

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

  // ---- ready-made native UI flows ---------------------------------------

  private static let flowMethods: Set<String> = [
    "startCaptureFlow",
    "startLivenessFlow",
    "startActiveLivenessFlow",
    "startVerificationFlow",
  ]

  private static func flowName(_ method: String) -> String {
    switch method {
    case "startLivenessFlow": return FaceFlowPresenter.liveness
    case "startActiveLivenessFlow": return FaceFlowPresenter.activeLiveness
    case "startVerificationFlow": return FaceFlowPresenter.verification
    default: return FaceFlowPresenter.capture
    }
  }

  private static func encodeArgs(_ args: [String: Any]) -> String? {
    guard
      let data = try? JSONSerialization.data(withJSONObject: args),
      let json = String(data: data, encoding: .utf8)
    else { return nil }
    return json
  }

  /// The capture flow hands back a file path so a full-resolution frame never crosses the
  /// bridge as a string. The web layer wants bytes, so swap it for base64 and drop the file.
  private static func inlineCapturedImage(_ json: String) -> String {
    guard
      let data = json.data(using: .utf8),
      var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      var value = object["value"] as? [String: Any],
      let path = value["imagePath"] as? String,
      let bytes = FileManager.default.contents(atPath: path)
    else { return json }

    value["imageBase64"] = bytes.base64EncodedString()
    value.removeValue(forKey: "imagePath")
    try? FileManager.default.removeItem(atPath: path)
    object["value"] = value

    guard
      let out = try? JSONSerialization.data(withJSONObject: object),
      let encoded = String(data: out, encoding: .utf8)
    else { return json }
    return encoded
  }
}

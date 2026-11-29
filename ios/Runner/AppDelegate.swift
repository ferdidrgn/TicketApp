import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let didFinish = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    if let controller = window?.rootViewController as? FlutterViewController {
      let iconChannel = FlutterMethodChannel(
        name: "com.tiyatrol.app/icon",
        binaryMessenger: controller.binaryMessenger
      )
      iconChannel.setMethodCallHandler { call, result in
        switch call.method {
        case "getIcon":
          result(UIApplication.shared.alternateIconName == "TiyatRolRibbon" ? "ribbon" : "classic")
        case "setIcon":
          guard let arguments = call.arguments as? [String: Any],
                let icon = arguments["icon"] as? String,
                icon == "classic" || icon == "ribbon" else {
            result(FlutterError(code: "invalid_icon", message: "Unknown app icon", details: nil))
            return
          }
          UIApplication.shared.setAlternateIconName(icon == "ribbon" ? "TiyatRolRibbon" : nil) { error in
            if let error = error {
              result(FlutterError(code: "icon_change_failed", message: error.localizedDescription, details: nil))
            } else {
              result(nil)
            }
          }
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    return didFinish
  }
}

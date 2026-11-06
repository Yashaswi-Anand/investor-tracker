import Flutter
import UIKit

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LauncherIconPlugin") {
      LauncherIconPlugin.register(with: registrar)
    }
  }
}

/// Switches between the alternate app icons compiled into the asset catalog
/// (AppIcon-diwali, AppIcon-newyear). Kept in this file so no Xcode target
/// membership has to change.
///
/// iOS always shows a system alert after an icon change. It cannot be
/// suppressed, which is why the Dart side applies a change once per icon
/// and only while the app is in the foreground.
final class LauncherIconPlugin: NSObject, FlutterPlugin {
  /// Icon name (as the Dart side and the config use it) → asset catalog set.
  /// nil is the primary icon.
  private static let iconSets: [String: String?] = [
    "default": nil,
    "diwali": "AppIcon-diwali",
    "newyear": "AppIcon-newyear",
  ]

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.socialriser.investor/launcher_icon",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(LauncherIconPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      result(UIApplication.shared.supportsAlternateIcons)
    case "current":
      let set = UIApplication.shared.alternateIconName
      let name = Self.iconSets.first { $0.value == set }?.key
      result(name)
    case "setIcon":
      guard
        let args = call.arguments as? [String: Any],
        let name = args["name"] as? String,
        let set = Self.iconSets[name]
      else {
        result(FlutterError(code: "unknown_icon", message: "No bundled icon by that name", details: nil))
        return
      }
      guard UIApplication.shared.supportsAlternateIcons else {
        result(false)
        return
      }
      if UIApplication.shared.alternateIconName == set {
        result(true)
        return
      }
      UIApplication.shared.setAlternateIconName(set) { error in
        DispatchQueue.main.async { result(error == nil) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

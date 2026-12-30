import Flutter
import UIKit
import UserNotifications
import FirebaseCore
import FirebaseMessaging

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "sambasku/share_video",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      ShareVideoComposer.handle(call, result: result)
    }
    FlutterMethodChannel(
      name: "sambasku/bejanjang_lok",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      Self.openBejanjangLok(call, result: result)
    }
  }

  /// Framework game (asset-3d/dev/godot/ios) baru dimuat saat dibuka, jadi
  /// tidak menambah waktu buka aplikasi.
  private static func openBejanjangLok(_ call: FlutterMethodCall, result: FlutterResult) {
    guard call.method == "open" else { return result(FlutterMethodNotImplemented) }
    let failed = FlutterError(code: "open_failed", message: nil, details: nil)
    let args = call.arguments as? [String: Any]
    guard
      let id = (args?["id"] as? String) ?? (args?["city"] as? String),
      let pack = args?["packPath"] as? String,
      FileManager.default.fileExists(atPath: pack),
      let scene = UIApplication.shared.connectedScenes
        .compactMap({ $0 as? UIWindowScene })
        .first(where: { $0.activationState == .foregroundActive }),
      let url = Bundle.main.privateFrameworksURL?
        .appendingPathComponent("BejanjangLok.framework"),
      let framework = Bundle(url: url), framework.load(),
      let type = NSClassFromString("BejanjangLok") as? NSObject.Type,
      let game = type.perform(NSSelectorFromString("shared"))?
        .takeUnretainedValue() as? NSObject,
      let opened = game.perform(
        NSSelectorFromString("open:"),
        with: [
          "id": id,
          "pack": pack,
          "api": (args?["apiUrl"] as? String) ?? "",
          "relay": (args?["relayUrl"] as? String) ?? "",
          "ticket": (args?["ticket"] as? String) ?? "",
          "scene": scene,
        ] as NSDictionary
      )?.takeUnretainedValue() as? NSNumber,
      opened.boolValue
    else { return result(failed) }
    // Peta bisa diunduh lagi, jadi tidak perlu memenuhi backup iCloud.
    var packFolder = URL(fileURLWithPath: pack).deletingLastPathComponent()
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? packFolder.setResourceValues(values)
    result(nil)
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Messaging.messaging().apnsToken = deviceToken
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }
}

import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var backupExclusionChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Explicitly forward notification delegate callbacks to FlutterAppDelegate
    // so scheduled notifications are delivered and displayed while the app is
    // in the foreground.
    UNUserNotificationCenter.current().delegate =
      self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard
      let registrar = engineBridge.pluginRegistry.registrar(
        forPlugin: "BalanceBackupExclusion"
      )
    else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "balance/backup_exclusion",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeDocumentsFromBackup" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard
        let path = call.arguments as? String,
        !path.isEmpty
      else {
        result(
          FlutterError(
            code: "invalid_path",
            message: "A documents directory path is required.",
            details: nil
          )
        )
        return
      }

      do {
        var directoryURL = URL(fileURLWithPath: path, isDirectory: true)
        var resourceValues = URLResourceValues()
        resourceValues.isExcludedFromBackup = true
        try directoryURL.setResourceValues(resourceValues)
        result(nil)
      } catch {
        result(
          FlutterError(
            code: "backup_exclusion_failed",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }
    backupExclusionChannel = channel
  }
}

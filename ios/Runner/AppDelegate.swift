import UIKit
import Flutter
import Firebase
import AppTrackingTransparency

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    GeneratedPluginRegistrant.register(with: self)
    registerTrackingChannel()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// App Tracking Transparency for `TrackingAuthorizationService` (Dart):
  /// `requestAuthorization` shows the system prompt if the user hasn't
  /// answered yet, and returns the status as a string.
  private func registerTrackingChannel() {
    guard let registrar = self.registrar(forPlugin: "TrackingTransparency") else { return }
    let channel = FlutterMethodChannel(
      name: "cadavre_exquisite/tracking", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "requestAuthorization" else {
        result(FlutterMethodNotImplemented)
        return
      }
      ATTrackingManager.requestTrackingAuthorization { status in
        DispatchQueue.main.async { result(Self.describe(status)) }
      }
    }
  }

  private static func describe(_ status: ATTrackingManager.AuthorizationStatus) -> String {
    switch status {
    case .authorized: return "authorized"
    case .denied: return "denied"
    case .restricted: return "restricted"
    case .notDetermined: return "notDetermined"
    @unknown default: return "notDetermined"
    }
  }
}

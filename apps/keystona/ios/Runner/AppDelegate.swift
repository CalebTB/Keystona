import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  /// The coral cover shown while the app is inactive (S5a), so the app
  /// switcher snapshot never shows the user's data.
  private var privacyCover: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    registerMotionChannel()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: keystona/motion

  /// `notificationSuccess` / `notificationWarning` play the system haptic
  /// notifications (Flutter's HapticFeedback only covers impacts).
  /// `isLowPowerMode` answers whether Low Power Mode is on; Dart asks again
  /// each time the app resumes, so nothing is pushed from here.
  private func registerMotionChannel() {
    guard let registrar = self.registrar(forPlugin: "KeystonaMotion") else { return }
    let channel = FlutterMethodChannel(
      name: "keystona/motion",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "notificationSuccess":
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        result(nil)
      case "notificationWarning":
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        result(nil)
      case "isLowPowerMode":
        result(ProcessInfo.processInfo.isLowPowerModeEnabled)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: App-switcher cover (S5a)

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    guard privacyCover == nil, let window = self.window else { return }
    // AuroraColors.coral, #FF3B62. Plain for now: the arch is added in P2.
    let cover = UIView(frame: window.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.backgroundColor = UIColor(
      red: 255.0 / 255.0,
      green: 59.0 / 255.0,
      blue: 98.0 / 255.0,
      alpha: 1
    )
    cover.isUserInteractionEnabled = false
    window.addSubview(cover)
    privacyCover = cover
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }
}

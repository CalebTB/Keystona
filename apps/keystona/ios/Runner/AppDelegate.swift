import Flutter
import MapKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  /// The coral cover shown while the app is inactive (S5a), so the app
  /// switcher snapshot never shows the user's data.
  private var privacyCover: UIView?
  private let addressSearch = AddressSearch()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    registerMotionChannel()
    registerAddressChannel()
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

  // MARK: keystona/address

  /// Onboarding address search through Apple Maps: `suggest` returns
  /// [{title, subtitle}] for the typed text; `resolve` returns
  /// {street, city, state, zip, country} for a picked suggestion.
  private func registerAddressChannel() {
    guard let registrar = self.registrar(forPlugin: "KeystonaAddress") else { return }
    let channel = FlutterMethodChannel(
      name: "keystona/address",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "suggest":
        self?.addressSearch.suggest(args["query"] as? String ?? "", result: result)
      case "resolve":
        self?.addressSearch.resolve(
          title: args["title"] as? String ?? "",
          subtitle: args["subtitle"] as? String ?? "",
          result: result
        )
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: App-switcher cover (S5a)

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    guard privacyCover == nil, let window = self.window else { return }
    // AuroraColors.coral, #FF3B62, with the same arch image as the launch
    // screen (A2's first frame), centred.
    let cover = UIView(frame: window.bounds)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.backgroundColor = UIColor(
      red: 255.0 / 255.0,
      green: 59.0 / 255.0,
      blue: 98.0 / 255.0,
      alpha: 1
    )
    cover.isUserInteractionEnabled = false
    if let image = UIImage(named: "LaunchArch") {
      let mark = UIImageView(image: image)
      mark.contentMode = .center
      mark.translatesAutoresizingMaskIntoConstraints = false
      cover.addSubview(mark)
      NSLayoutConstraint.activate([
        mark.centerXAnchor.constraint(equalTo: cover.centerXAnchor),
        mark.centerYAnchor.constraint(equalTo: cover.centerYAnchor),
      ])
    }
    window.addSubview(cover)
    privacyCover = cover
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }
}

/// Apple Maps address search for onboarding (no API key, no location
/// permission). Only the newest `suggest` call gets real results; an older
/// one still waiting is answered with an empty list.
final class AddressSearch: NSObject, MKLocalSearchCompleterDelegate {
  private let completer = MKLocalSearchCompleter()
  private var pending: FlutterResult?

  override init() {
    super.init()
    completer.delegate = self
    completer.resultTypes = .address
    // Bias toward the US; homes are US addresses.
    completer.region = MKCoordinateRegion(
      center: CLLocationCoordinate2D(latitude: 39.5, longitude: -98.35),
      span: MKCoordinateSpan(latitudeDelta: 40, longitudeDelta: 60)
    )
  }

  func suggest(_ query: String, result: @escaping FlutterResult) {
    pending?([])
    pending = nil
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty {
      result([])
      return
    }
    if trimmed == completer.queryFragment && !completer.isSearching {
      result(rows(completer.results))
      return
    }
    pending = result
    completer.queryFragment = trimmed
  }

  func resolve(title: String, subtitle: String, result: @escaping FlutterResult) {
    let request = MKLocalSearch.Request()
    request.naturalLanguageQuery = subtitle.isEmpty ? title : "\(title), \(subtitle)"
    request.resultTypes = .address
    MKLocalSearch(request: request).start { response, _ in
      guard let mark = response?.mapItems.first?.placemark else {
        result(nil)
        return
      }
      let street = [mark.subThoroughfare, mark.thoroughfare]
        .compactMap { $0 }
        .joined(separator: " ")
      result([
        "street": street.isEmpty ? title : street,
        "city": mark.locality ?? "",
        "state": mark.administrativeArea ?? "",
        "zip": mark.postalCode ?? "",
        "country": mark.isoCountryCode ?? "",
      ])
    }
  }

  func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
    pending?(rows(completer.results))
    pending = nil
  }

  func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
    pending?(FlutterError(code: "search_failed", message: nil, details: nil))
    pending = nil
  }

  private func rows(_ results: [MKLocalSearchCompletion]) -> [[String: String]] {
    results.prefix(5).map { ["title": $0.title, "subtitle": $0.subtitle] }
  }
}

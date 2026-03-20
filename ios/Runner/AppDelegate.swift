import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let captureChannelName = "rook/screen_capture/methods"
  private let captureEventChannelName = "rook/screen_capture/events"
  private let captureStreamHandler = ScreenCaptureStreamHandler()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    DispatchQueue.main.async { [weak self] in
      self?.configureScreenCaptureChannels()
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func configureScreenCaptureChannels() {
    guard
      let controller = window?.rootViewController as? FlutterViewController
    else {
      return
    }

    let methodChannel = FlutterMethodChannel(
      name: captureChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    methodChannel.setMethodCallHandler { _, result in
      result(UIScreen.main.isCaptured)
    }

    let eventChannel = FlutterEventChannel(
      name: captureEventChannelName,
      binaryMessenger: controller.binaryMessenger
    )
    eventChannel.setStreamHandler(captureStreamHandler)
    captureStreamHandler.start()
  }
}

final class ScreenCaptureStreamHandler: NSObject, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    eventSink = events
    events(UIScreen.main.isCaptured)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  func start() {
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleCaptureChange),
      name: UIScreen.capturedDidChangeNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleCaptureChange),
      name: UIApplication.userDidTakeScreenshotNotification,
      object: nil
    )
  }

  @objc private func handleCaptureChange() {
    eventSink?(UIScreen.main.isCaptured)
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }
}

import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let skyAudio = SkyAudioBridge()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let registrar = engineBridge.applicationRegistrar
    let messenger = registrar.messenger()

    let audioChannel = FlutterMethodChannel(
      name: "com.heureka/audio",
      binaryMessenger: messenger
    )
    audioChannel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "play",
            let args = call.arguments as? [String: Any],
            let asset = args["asset"] as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      let volume = (args["volume"] as? NSNumber)?.floatValue ?? 0.65
      let assetKey = FlutterDartProject.lookupKey(forAsset: asset)
      self?.skyAudio.play(assetKey: assetKey, volume: volume)
      result(true)
    }

    let shareChannel = FlutterMethodChannel(
      name: "com.heureka/share",
      binaryMessenger: messenger
    )
    shareChannel.setMethodCallHandler { call, result in
      guard call.method == "shareImage",
            let args = call.arguments as? [String: Any],
            let typedBytes = args["bytes"] as? FlutterStandardTypedData else {
        result(FlutterMethodNotImplemented)
        return
      }
      let fileName = (args["fileName"] as? String) ?? "heureka_discovery.png"
      let text = (args["text"] as? String) ?? ""
      let presented = SkyShareBridge.shareImage(
        data: typedBytes.data,
        fileName: fileName,
        text: text
      )
      result(presented)
    }
  }
}

private final class SkyAudioBridge: NSObject, AVAudioPlayerDelegate {
  private var assetDataCache: [String: Data] = [:]
  private var activePlayers: [AVAudioPlayer] = []
  private var sessionConfigured = false

  func play(assetKey: String, volume: Float) {
    configureAmbientSessionIfNeeded()
    guard let data = loadAssetData(assetKey: assetKey) else { return }

    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      do {
        let player = try AVAudioPlayer(data: data, fileTypeHint: AVFileType.wav.rawValue)
        player.delegate = self
        player.volume = max(0.0, min(1.0, volume))
        player.prepareToPlay()
        if self.activePlayers.count >= 6 {
          self.activePlayers.removeFirst().stop()
        }
        self.activePlayers.append(player)
        player.play()
      } catch {
        // Silently ignore audio decode failure so tactile UX never stalls.
      }
    }
  }

  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    DispatchQueue.main.async { [weak self] in
      self?.activePlayers.removeAll { $0 === player }
    }
  }

  private func configureAmbientSessionIfNeeded() {
    guard !sessionConfigured else { return }
    sessionConfigured = true
    do {
      try AVAudioSession.sharedInstance().setCategory(
        .ambient,
        mode: .default,
        options: [.mixWithOthers]
      )
      try AVAudioSession.sharedInstance().setActive(true, options: [])
    } catch {
      // Ambient audio session is best-effort.
    }
  }

  private func loadAssetData(assetKey: String) -> Data? {
    if let cached = assetDataCache[assetKey] {
      return cached
    }
    guard let path = Bundle.main.path(forResource: assetKey, ofType: nil),
          let data = FileManager.default.contents(atPath: path) else {
      return nil
    }
    assetDataCache[assetKey] = data
    return data
  }
}

private enum SkyShareBridge {
  static func shareImage(data: Data, fileName: String, text: String) -> Bool {
    let safeName = fileName.replacingOccurrences(of: "/", with: "_")
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(safeName)
    do {
      try data.write(to: url, options: .atomic)
    } catch {
      return false
    }

    guard let presenter = topViewController() else {
      return false
    }

    var items: [Any] = [url]
    if !text.isEmpty {
      items.append(text)
    }
    let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if let popover = controller.popoverPresentationController {
      popover.sourceView = presenter.view
      popover.sourceRect = CGRect(
        x: presenter.view.bounds.midX,
        y: presenter.view.bounds.maxY - 96,
        width: 1,
        height: 1
      )
      popover.permittedArrowDirections = [.down]
    }
    DispatchQueue.main.async {
      presenter.present(controller, animated: true)
    }
    return true
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let keyWindow = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
    var current = keyWindow?.rootViewController
    while let presented = current?.presentedViewController {
      current = presented
    }
    return current
  }
}

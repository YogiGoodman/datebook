import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    OpenedFiles.shared.receive(connectionOptions.urlContexts)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    OpenedFiles.shared.receive(URLContexts)
    super.scene(scene, openURLContexts: URLContexts)
  }
}

/// Hands files opened in Datebook to Dart (spec 012 story 2.1), keeping any
/// that arrive before Dart listens.
final class OpenedFiles {
  static let shared = OpenedFiles()

  private var channel: FlutterMethodChannel?
  private var waiting: [[String: Any]] = []
  private var listening = false

  func attach(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "datebook/opened_files", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self, call.method == "listen" else { return result(FlutterMethodNotImplemented) }
      listening = true
      result(waiting)
      waiting = []
    }
    self.channel = channel
  }

  func receive(_ contexts: Set<UIOpenURLContext>) {
    for context in contexts where context.url.isFileURL {
      let file = read(context.url)
      if listening, let channel {
        channel.invokeMethod("opened", arguments: file)
      } else {
        waiting.append(file)
      }
    }
  }

  // An unreadable file goes on with no name, so Dart says it couldn't read it.
  private func read(_ url: URL) -> [String: Any] {
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    guard let data = try? Data(contentsOf: url) else {
      return ["name": "", "bytes": FlutterStandardTypedData(bytes: Data())]
    }
    // iOS copies opened files into Documents/Inbox; they aren't kept.
    let inbox = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("Inbox")
    if url.standardizedFileURL.path.hasPrefix(inbox.standardizedFileURL.path) {
      try? FileManager.default.removeItem(at: url)
    }
    return ["name": url.lastPathComponent, "bytes": FlutterStandardTypedData(bytes: data)]
  }
}

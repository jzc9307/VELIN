import AppKit
import Darwin

@MainActor private final class QuitHarness: NSObject, NSApplicationDelegate {
    let delegate: AppDelegate
    let marker: URL

    init(root: URL) {
        delegate = AppDelegate(model: AppModel(store: SessionStore(root: root)))
        marker = root.appendingPathComponent("quit.txt")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // The handoff state is set only after AppUpdates saves and starts the helper.
        delegate.model.updates.installed = true
        DispatchQueue.main.async { NSApp.terminate(nil) }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        let reply = delegate.applicationShouldTerminate(sender)
        guard reply == .terminateNow else {
            FileHandle.standardError.write(Data("Updater handoff returned a deferred quit.\n".utf8))
            exit(1)
        }
        return reply
    }

    func applicationWillTerminate(_ notification: Notification) {
        try! Data("AppKit completed quit".utf8).write(to: marker)
    }
}

@main struct UpdateQuitTests {
    @MainActor static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        let harness = QuitHarness(root: URL(fileURLWithPath: CommandLine.arguments[1]))
        app.delegate = harness
        withExtendedLifetime(harness) { app.run() }
    }
}

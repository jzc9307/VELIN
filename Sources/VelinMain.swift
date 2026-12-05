import AppKit

@main struct VelinMain {
    @MainActor static func main() {
        let app = NSApplication.shared
        if let other = NSRunningApplication.runningApplications(withBundleIdentifier: "app.velin.assistant").first(where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }) {
            other.activate(options: []); return
        }
        let delegate = AppDelegate(model: AppModel()); app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

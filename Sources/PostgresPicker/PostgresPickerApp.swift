import AppKit
import SwiftUI

@main
struct PostgresPickerApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @StateObject private var store = ClusterStore()

    var body: some Scene {
        Window("Postgres Picker", id: "main") {
            ContentView(store: store)
                .frame(minWidth: 420, minHeight: 220)
        }
        .defaultSize(width: 480, height: 300)
        .windowResizability(.contentMinSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Needed when started with `swift run` (no app bundle).
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

import AppKit
import PostgresPickerCore

@MainActor
final class ClusterStore: ObservableObject {
    @Published private(set) var clusters: [Cluster] = []
    @Published private(set) var running: Set<Cluster.ID> = []
    @Published private(set) var busy: Cluster.ID?
    @Published var selection: Cluster.ID?
    @Published var message: String?

    private var timer: Timer?
    private var keyMonitor: Any?

    init() {
        refresh()
        selection = clusters.first(where: { running.contains($0.id) })?.id ?? clusters.first?.id
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            MainActor.assumeIsolated {
                self?.handleKey(event) == true ? nil : event
            }
        }
    }

    func refresh() {
        clusters = PostgresApp.loadClusters()
        running = Set(clusters.filter(\.isRunning).map(\.id))
        if selection.map({ id in !clusters.contains { $0.id == id } }) ?? true {
            selection = clusters.first?.id
        }
    }

    /// Stops a running cluster. Starts a stopped cluster after it stops all other clusters.
    func toggle(_ id: Cluster.ID) {
        guard busy == nil, let cluster = clusters.first(where: { $0.id == id }) else { return }
        busy = cluster.id
        message = nil
        let shouldStop = running.contains(cluster.id)
        let others = clusters.filter { $0.id != cluster.id && running.contains($0.id) }

        Task.detached {
            var failure: String?
            do {
                if shouldStop {
                    try PostgresApp.stop(cluster)
                } else {
                    for other in others { try PostgresApp.stop(other) }
                    try PostgresApp.start(cluster)
                }
            } catch {
                failure = error.localizedDescription
            }
            await MainActor.run { [failure] in
                self.busy = nil
                self.message = failure
                self.refresh()
            }
        }
    }

    /// Returns true when the key was used.
    private func handleKey(_ event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option])
        guard modifiers.isEmpty else { return false }
        let ids = clusters.map(\.id)
        let current = selection.flatMap { ids.firstIndex(of: $0) }
        let isNavigation = [125, 126].contains(event.keyCode) || ["j", "k"].contains(event.charactersIgnoringModifiers)
        // A held key must not toggle a cluster again and again.
        if event.isARepeat && !isNavigation { return true }

        switch (event.keyCode, event.charactersIgnoringModifiers ?? "") {
        case (126, _), (_, "k"): // up arrow
            if !ids.isEmpty { selection = ids[max((current ?? ids.count) - 1, 0)] }
        case (125, _), (_, "j"): // down arrow
            if !ids.isEmpty { selection = ids[min((current ?? -1) + 1, ids.count - 1)] }
        case (36, _), (76, _), (_, " "): // return, keypad enter, space
            if let selection { toggle(selection) }
        case (53, _): // escape
            NSApp.hide(nil)
        case (_, "r"):
            message = nil
            refresh()
        case (_, "q"):
            NSApp.terminate(nil)
        case (_, let key):
            guard let number = Int(key), number >= 1, number <= ids.count else { return false }
            selection = ids[number - 1]
            toggle(ids[number - 1])
        }
        return true
    }
}

import PostgresPickerCore
import SwiftUI

/// Keys are handled in ClusterStore, so they work wherever focus is in the window.
struct ContentView: View {
    @ObservedObject var store: ClusterStore

    var body: some View {
        VStack(spacing: 0) {
            List(selection: $store.selection) {
                ForEach(Array(store.clusters.enumerated()), id: \.element.id) { index, cluster in
                    ClusterRow(
                        index: index + 1,
                        cluster: cluster,
                        isRunning: store.running.contains(cluster.id),
                        isBusy: store.busy == cluster.id
                    )
                    .tag(cluster.id)
                }
            }
            .contextMenu(forSelectionType: Cluster.ID.self, menu: { _ in }) { ids in
                if let id = ids.first { store.toggle(id) }
            }
            .overlay {
                if store.clusters.isEmpty {
                    ContentUnavailableView("No Postgres.app servers", systemImage: "cylinder.split.1x2")
                }
            }

            Divider()
            footer
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let message = store.message {
                Text(message)
                    .font(.caption.monospaced())
                    .foregroundStyle(.red)
                    .textSelection(.enabled)
                    .lineLimit(6)
            }
            Text("↑↓ / j k  select   ⏎ / space  start·stop   1–9  start·stop row   r  refresh   esc  hide   q  quit")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

struct ClusterRow: View {
    let index: Int
    let cluster: Cluster
    let isRunning: Bool
    let isBusy: Bool

    var body: some View {
        HStack(spacing: 10) {
            Text(verbatim: "\(index)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 14)
            Group {
                if isBusy {
                    ProgressView().controlSize(.small)
                } else {
                    Circle()
                        .fill(isRunning ? Color.green : Color.secondary.opacity(0.4))
                        .frame(width: 10, height: 10)
                }
            }
            .frame(width: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: cluster.name).fontWeight(isRunning ? .semibold : .regular)
                Text(verbatim: "PG \(cluster.version ?? "?") · port \(cluster.port) · \(cluster.dataDirName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(isRunning ? "running" : "stopped")
                .font(.caption)
                .foregroundStyle(isRunning ? .green : .secondary)
        }
        .padding(.vertical, 3)
    }
}

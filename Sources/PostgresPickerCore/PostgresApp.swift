import Foundation

/// Reads the server list from Postgres.app and controls servers with pg_ctl.
public enum PostgresApp {
    public static let preferencesDomain = "com.postgresapp.Postgres2"
    public static let dialogExecutable = "/Applications/Postgres.app/Contents/MacOS/PostgresPermissionDialog"

    /// Servers as registered in Postgres.app, in the same order.
    public static func loadClusters() -> [Cluster] {
        let domain = preferencesDomain as CFString
        CFPreferencesAppSynchronize(domain)
        let value = CFPreferencesCopyAppValue("Servers" as CFString, domain)
        return clusters(fromServers: value as? [[String: Any]] ?? [])
    }

    public static func clusters(fromServers servers: [[String: Any]]) -> [Cluster] {
        servers.compactMap { server in
            guard let name = server["name"] as? String,
                  let binPath = server["binPath"] as? String,
                  let varPath = server["varPath"] as? String
            else { return nil }
            let port = (server["port"] as? NSNumber)?.intValue ?? 5432
            return Cluster(name: name, binPath: binPath, varPath: varPath, port: port)
        }
    }

    /// pg_ctl arguments that start the server the same way Postgres.app does.
    public static func startArguments(for cluster: Cluster, withPermissionDialog: Bool) -> [String] {
        var options = "-p \(cluster.port)"
        if withPermissionDialog {
            options += " -c shared_preload_libraries=auth_permission_dialog"
            options += " -c auth_permission_dialog.dialog_executable_path=\(dialogExecutable)"
        }
        return ["start", "-D", cluster.varPath, "-w", "-l", cluster.logPath, "-o", options]
    }

    public static func stopArguments(for cluster: Cluster) -> [String] {
        ["stop", "-D", cluster.varPath, "-m", "fast", "-w"]
    }

    /// Postgres.app ships the permission dialog plugin for its bundled versions.
    static func hasPermissionDialog(_ cluster: Cluster) -> Bool {
        let lib = (cluster.binPath as NSString).deletingLastPathComponent + "/lib/postgresql/auth_permission_dialog"
        let fm = FileManager.default
        return fm.isExecutableFile(atPath: dialogExecutable)
            && (fm.fileExists(atPath: lib + ".dylib") || fm.fileExists(atPath: lib + ".so"))
    }

    public static func start(_ cluster: Cluster) throws {
        let args = startArguments(for: cluster, withPermissionDialog: hasPermissionDialog(cluster))
        do {
            try pgCtl(cluster, args)
        } catch let error as CommandError {
            throw CommandError(message: error.message + "\n" + logTail(cluster))
        }
    }

    public static func stop(_ cluster: Cluster) throws {
        try pgCtl(cluster, stopArguments(for: cluster))
    }

    private static func pgCtl(_ cluster: Cluster, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: cluster.binPath + "/pg_ctl")
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        process.standardInput = FileHandle.nullDevice
        try process.run()
        let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw CommandError(message: output.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private static func logTail(_ cluster: Cluster, lines: Int = 5) -> String {
        guard let text = try? String(contentsOfFile: cluster.logPath, encoding: .utf8) else { return "" }
        return text.split(separator: "\n").suffix(lines).joined(separator: "\n")
    }
}

public struct CommandError: LocalizedError {
    public let message: String
    public var errorDescription: String? { message }
}

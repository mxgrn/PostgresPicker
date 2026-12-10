import Foundation

/// A Postgres.app server (one data directory).
public struct Cluster: Identifiable, Hashable, Sendable {
    public let name: String
    public let binPath: String
    public let varPath: String
    public let port: Int

    public var id: String { varPath }

    public init(name: String, binPath: String, varPath: String, port: Int) {
        self.name = name
        self.binPath = binPath
        self.varPath = varPath
        self.port = port
    }

    /// Major version from PG_VERSION in the data directory.
    public var version: String? {
        (try? String(contentsOfFile: varPath + "/PG_VERSION", encoding: .utf8))?
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var dataDirName: String { (varPath as NSString).lastPathComponent }

    public var logPath: String { varPath + "/postgresql.log" }

    /// True when postmaster.pid exists and its process is alive.
    public var isRunning: Bool {
        guard let pid = Self.postmasterPID(varPath: varPath) else { return false }
        return kill(pid, 0) == 0 || errno == EPERM
    }

    static func postmasterPID(varPath: String) -> pid_t? {
        guard let text = try? String(contentsOfFile: varPath + "/postmaster.pid", encoding: .utf8),
              let first = text.split(separator: "\n").first,
              let pid = pid_t(first.trimmingCharacters(in: .whitespaces))
        else { return nil }
        return pid
    }
}

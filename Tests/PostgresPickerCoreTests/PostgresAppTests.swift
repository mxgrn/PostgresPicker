import PostgresPickerCore
import XCTest

final class PostgresAppTests: XCTestCase {
    func testParsesServersAndSkipsIncompleteEntries() {
        let clusters = PostgresApp.clusters(fromServers: [
            ["name": "PostgreSQL 19", "binPath": "/pg/19/bin", "varPath": "/data/var-19", "port": 5433],
            ["name": "Broken", "binPath": "/pg/18/bin"],
        ])

        XCTAssertEqual(clusters, [Cluster(name: "PostgreSQL 19", binPath: "/pg/19/bin", varPath: "/data/var-19", port: 5433)])
    }

    func testStartArgumentsMatchPostgresApp() {
        let cluster = Cluster(name: "PG", binPath: "/pg/bin", varPath: "/data/var 19", port: 5432)

        XCTAssertEqual(PostgresApp.startArguments(for: cluster, withPermissionDialog: true), [
            "start", "-D", "/data/var 19", "-w", "-l", "/data/var 19/postgresql.log", "-o",
            "-p 5432 -c shared_preload_libraries=auth_permission_dialog"
                + " -c auth_permission_dialog.dialog_executable_path=/Applications/Postgres.app/Contents/MacOS/PostgresPermissionDialog",
        ])
        XCTAssertEqual(PostgresApp.startArguments(for: cluster, withPermissionDialog: false).last, "-p 5432")
    }

    func testIsRunningReadsPostmasterPID() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let cluster = Cluster(name: "PG", binPath: "/pg/bin", varPath: dir.path, port: 5432)
        XCTAssertFalse(cluster.isRunning)

        try "\(getpid())\n\(dir.path)\n".write(to: dir.appendingPathComponent("postmaster.pid"), atomically: true, encoding: .utf8)

        XCTAssertTrue(cluster.isRunning)
    }
}

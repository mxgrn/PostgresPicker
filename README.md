# Postgres Picker

A small macOS window app that lists the servers registered in Postgres.app and starts or stops them from the keyboard.
Only one server runs at a time: when you start a server, Postgres Picker first stops the server that runs.

<img src="docs/screenshot.png" width="526" alt="Postgres Picker window with four Postgres.app servers; PostgreSQL 19 is running">

- The server list (name, data dir, port, binaries) comes from Postgres.app preferences (`com.postgresapp.Postgres2`).
- Servers are started with `pg_ctl` and the same options that Postgres.app uses (including its client permission dialog).
- The log goes to `<data dir>/postgresql.log`.

## Keys

| Key | Action |
| --- | --- |
| ↑ ↓ / j k | Select |
| Return / Space | Start or stop the selected server |
| 1–9 | Start or stop that row |
| r | Refresh |
| Esc | Hide |
| q | Quit |

## Build

```sh
./scripts/build-app.sh            # builds "build/Postgres Picker.app"
./scripts/build-app.sh --install  # also copies it to /Applications
swift test
```

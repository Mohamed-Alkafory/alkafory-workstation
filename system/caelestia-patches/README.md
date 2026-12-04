# Caelestia bar patches

Caelestia 2.5.0 has no native dock entry and no localised keyboard indicator,
so this repo carries two small, reversible patches. They touch **package-owned
files** under `/etc/xdg/quickshell/caelestia/`.

## What is patched

### 1. `AppDock.qml` + `Bar.qml` — pinned apps in the bar

`AppDock.qml` renders `GlobalConfig.launcher.favouriteApps` (Brave and VS Code
by default) as a vertical icon column. It:

- resolves entries from `DesktopEntries.applications.values`, because the
  `byId` lookup is not reactive and is often null during startup;
- launches on click;
- shows a small dot under a running app based on the Hyprland window class.

`Bar.qml` gets one extra delegate before `clock`:

```qml
DelegateChoice {
    roleValue: "apps"
    delegate: EntryWrapper {
        AppDock {
            objectName: "taskbarAppDock"
        }
    }
}
```

`config/caelestia/shell.json` enables the `apps` entry before `clock` and pins:

```json
"launcher": { "favouriteApps": ["brave-browser", "code-oss"] }
```

### 2. `StatusIcons.qml` — `En` / `ar` keyboard label

Hyprland reports `us` / `ara`. The patch maps them for display and gives the
indicator a slightly bolder mono font:

- `us → En`
- `ara → ar`
- unknown layouts fall back to the raw code.

`StatusIcons.patch` is the original generated diff, kept for reference. The
apply script performs the same edit idempotently.

## Apply

```bash
pkexec ./scripts/apply-caelestia-patches.sh
```

The script:

1. refuses to run unless it is root;
2. derives the real user's home (via `PKEXEC_UID` / `SUDO_USER`);
3. copies `Bar.qml`, `StatusIcons.qml`, and any existing `AppDock.qml` to
   `~/.local/state/backups/caelestia-patches-<timestamp>/`;
4. installs `AppDock.qml`;
5. adds the `apps` delegate if missing;
6. patches the keyboard label block if missing;
7. verifies each edit and fails with a restore hint if an anchor is missing.

Then restart the shell:

```bash
caelestia shell -r
```

## After a Caelestia update

Package updates can overwrite both files. Re-run the apply script. If the
upstream QML changed enough that an anchor is not found, the script exits
without a partial edit; restore from the printed backup and update the patch.

## Restore

```bash
sudo cp ~/.local/state/backups/caelestia-patches-<timestamp>/Bar.qml \
  /etc/xdg/quickshell/caelestia/modules/bar/Bar.qml
sudo cp ~/.local/state/backups/caelestia-patches-<timestamp>/StatusIcons.qml \
  /etc/xdg/quickshell/caelestia/modules/bar/components/StatusIcons.qml
sudo rm -f /etc/xdg/quickshell/caelestia/modules/bar/components/AppDock.qml
caelestia shell -r
```

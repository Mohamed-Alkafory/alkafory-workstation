#!/usr/bin/env bash
# Re-apply the local Caelestia bar patches:
#   1. AppDock.qml (pinned apps in the left bar)
#   2. Bar.qml "apps" delegate
#   3. StatusIcons.qml En/ar keyboard labels + font
#
# Package-owned files: this script backs them up and is safe to re-run.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PATCH_DIR="$REPO_DIR/system/caelestia-patches"
BAR="/etc/xdg/quickshell/caelestia/modules/bar/Bar.qml"
STATUS="/etc/xdg/quickshell/caelestia/modules/bar/components/StatusIcons.qml"
APP_DOCK="/etc/xdg/quickshell/caelestia/modules/bar/components/AppDock.qml"
STAMP="$(date +%Y%m%d-%H%M%S)"

[[ ${EUID} -eq 0 ]] || { echo "Run as root (sudo or pkexec)." >&2; exit 1; }

if [[ -n "${PKEXEC_UID:-}" ]]; then
    TARGET_HOME="$(getent passwd "$PKEXEC_UID" | cut -d: -f6)"
    TARGET_UID="$PKEXEC_UID"
elif [[ -n "${SUDO_USER:-}" ]]; then
    TARGET_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
    TARGET_UID="$(id -u "$SUDO_USER")"
else
    TARGET_HOME="/root"
    TARGET_UID=0
fi
BACKUP="$TARGET_HOME/.local/state/backups/caelestia-patches-$STAMP"

[[ -f "$BAR" && -f "$STATUS" ]] || {
    echo "Caelestia bar files not found. Is caelestia-shell installed?" >&2
    exit 1
}
[[ -f "$PATCH_DIR/AppDock.qml" ]] || {
    echo "Missing $PATCH_DIR/AppDock.qml" >&2
    exit 1
}

mkdir -p "$BACKUP"
for f in "$BAR" "$STATUS" "$APP_DOCK"; do
    [[ -f "$f" ]] && cp -a "$f" "$BACKUP/$(basename "$f")"
done
chown -R "$TARGET_UID:$TARGET_UID" "$BACKUP" 2>/dev/null || true
echo "Backup: $BACKUP"

# --- 1. AppDock component -------------------------------------------------
install -o root -g root -m 644 "$PATCH_DIR/AppDock.qml" "$APP_DOCK"
echo "Installed AppDock.qml"

# --- 2. Bar.qml: add the "apps" delegate before "clock" -------------------
if grep -q 'roleValue: "apps"' "$BAR"; then
    echo "Bar.qml already patched"
else
    python3 - "$BAR" <<'PY'
import pathlib
import sys

p = pathlib.Path(sys.argv[1])
s = p.read_text()
anchor = '''            DelegateChoice {
                roleValue: "clock"'''
addition = '''            DelegateChoice {
                roleValue: "apps"
                delegate: EntryWrapper {
                    AppDock {
                        objectName: "taskbarAppDock"
                    }
                }
            }
'''
if s.count(anchor) != 1:
    raise SystemExit("ERROR: clock delegate anchor not found exactly once")
p.write_text(s.replace(anchor, addition + anchor, 1))
PY
    grep -q 'roleValue: "apps"' "$BAR" || {
        echo "ERROR: Bar.qml patch verification failed; restore from $BACKUP" >&2
        exit 1
    }
    echo "Patched Bar.qml"
fi

# --- 3. StatusIcons.qml: En/ar labels + font ------------------------------
if grep -q 'kbLayoutLabels' "$STATUS"; then
    echo "StatusIcons.qml already patched"
else
    python3 - "$STATUS" <<'PY'
import pathlib
import sys

p = pathlib.Path(sys.argv[1])
s = p.read_text()

anchor = "    readonly property int spacing: Tokens.spacing.medium / 2\n"
if s.count(anchor) != 1:
    raise SystemExit("ERROR: spacing anchor not found exactly once")
s = s.replace(
    anchor,
    anchor
    + "\n    // Friendly labels for the bar keyboard-layout indicator\n"
    + "    readonly property var kbLayoutLabels: ({\n"
    + '        us: "En",\n'
    + '        ara: "ar"\n'
    + "    })\n",
    1,
)

old = '''                        StyledText {
                            animate: true
                            text: Hypr.kbLayout
                            color: root.colour
                            font: Tokens.font.mono.medium
                        }'''
new = '''                        StyledText {
                            animate: true
                            text: root.kbLayoutLabels[Hypr.kbLayout] ?? Hypr.kbLayout
                            color: root.colour
                            font: Tokens.font.mono.builders.medium.family("CaskaydiaCove Nerd Font Mono").weight(Font.DemiBold).letterSpacing(0.5).build()
                        }'''
if s.count(old) != 1:
    raise SystemExit("ERROR: keyboard delegate block not found exactly once")
p.write_text(s.replace(old, new, 1))
PY
    grep -q 'kbLayoutLabels' "$STATUS" || {
        echo "ERROR: StatusIcons.qml patch verification failed; restore from $BACKUP" >&2
        exit 1
    }
    echo "Patched StatusIcons.qml"
fi

echo
echo "Patches applied. Restart the shell as your user:"
echo "  caelestia shell -r"
echo "If it hangs, the shell usually restarts anyway; see 'caelestia shell -l'."

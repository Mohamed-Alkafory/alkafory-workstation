pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.launcher.services

ColumnLayout {
    id: root

    readonly property var pinned: GlobalConfig.launcher.favouriteApps

    implicitWidth: Tokens.sizes.bar.innerWidth
    spacing: Tokens.spacing.extraSmall

    Repeater {
        model: root.pinned

        delegate: Item {
            id: entryItem

            required property string modelData

            readonly property var entry: {
                const apps = DesktopEntries.applications.values;
                for (const app of apps) {
                    if (app.id === entryItem.modelData)
                        return app;
                }
                return null;
            }
            readonly property bool running: {
                if (!entryItem.entry)
                    return false;
                const cls = entryItem.entry.startupClass || entryItem.entry.id;
                return Hypr.toplevels?.values?.some(t => t.lastIpcObject?.class === cls) ?? false;
            }

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: Tokens.sizes.bar.innerWidth
            implicitHeight: Tokens.sizes.bar.innerWidth

            StateLayer {
                anchors.fill: parent
                radius: Tokens.rounding.full
                onClicked: {
                    if (entryItem.entry)
                        Apps.launch(entryItem.entry);
                }
            }

            IconImage {
                anchors.centerIn: parent
                asynchronous: true
                source: entryItem.entry ? Quickshell.iconPath(entryItem.entry.icon, "image-missing") : ""
                implicitSize: Tokens.sizes.bar.innerWidth - Tokens.padding.small * 2
            }

            StyledRect {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Tokens.padding.extraSmall
                implicitWidth: 4
                implicitHeight: 4
                radius: Tokens.rounding.full
                color: Colours.palette.m3primary
                visible: entryItem.running
            }
        }
    }
}

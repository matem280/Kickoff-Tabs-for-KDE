/*
    SPDX-FileCopyrightText: 2016 John Salatas <jsalatas@gmail.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Two rows of tabs: the upper one is shown in the menu, the lower one is hidden.
Column {
    id: configButtons

    // ["bookmark:t", "oftenUsed:f", ...] as stored in the configuration
    property var menuItems: []

    signal edited(var items)

    readonly property int cellWidth: Kirigami.Units.gridUnit * 6
    readonly property int cellHeight: Kirigami.Units.gridUnit * 5
    readonly property var definitions: ({
        bookmark: { icon: "bookmarks-symbolic", text: i18n("Favorites") },
        application: { icon: "applications-all-symbolic", text: i18n("Applications") },
        computer: { icon: "computer-symbolic", text: i18n("Computer") },
        used: { icon: "view-history-symbolic", text: i18n("History") },
        oftenUsed: { icon: "office-chart-pie-symbolic", text: i18n("Often Used") },
        leave: { icon: "system-log-out-symbolic", text: i18n("Leave") },
    })
    readonly property var active: names(true)
    readonly property var inactive: names(false)

    spacing: Kirigami.Units.smallSpacing

    function names(enabled) {
        return Array.from(menuItems)
            .map(entry => entry.split(":"))
            .filter(([name, state]) => name in definitions && (state === "t") === enabled)
            .map(([name]) => name);
    }

    // Moves a tab into a row, in front of the tab at the given position
    function moveTab(name, enable, position) {
        const rows = [active.slice(), inactive.slice()];
        const from = rows[0].includes(name) ? rows[0] : rows[1];
        if (from === rows[0] && !enable && from.length === 1) {
            return; // at least one tab has to stay
        }
        from.splice(from.indexOf(name), 1);
        const to = rows[enable ? 0 : 1];
        to.splice(Math.max(0, Math.min(position, to.length)), 0, name);
        edited(rows[0].map(n => n + ":t").concat(rows[1].map(n => n + ":f")));
    }

    component TabRow: Rectangle {
        id: tabRow

        property var names: []
        property bool enabledRow: true

        width: configButtons.cellWidth * 6
        height: configButtons.cellHeight
        radius: Kirigami.Units.cornerRadius
        color: dropArea.containsDrag ? Kirigami.Theme.alternateBackgroundColor : "transparent"
        border.width: 1
        border.color: dropArea.containsDrag ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor

        DropArea {
            id: dropArea
            anchors.fill: parent
            keys: ["kickoff-tab"]
            onDropped: drop => {
                const position = Math.floor(drop.x / configButtons.cellWidth);
                // Dropping deletes the dragged delegate, so finish the drop event first
                Qt.callLater(configButtons.moveTab, drop.source.tabName, tabRow.enabledRow, position);
            }
        }

        Repeater {
            model: tabRow.names

            Item {
                id: cell

                required property string modelData
                required property int index

                x: index * configButtons.cellWidth
                width: configButtons.cellWidth
                height: configButtons.cellHeight

                MouseArea {
                    id: dragArea
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    preventStealing: true
                    drag.target: tabItem
                    onReleased: {
                        tabItem.Drag.drop();
                        tabItem.x = 0;
                        tabItem.y = 0;
                    }
                }

                KickoffConfigurationButton {
                    id: tabItem

                    readonly property string tabName: cell.modelData

                    width: cell.width
                    height: cell.height
                    icon: configButtons.definitions[tabName].icon
                    text: configButtons.definitions[tabName].text

                    Drag.active: dragArea.drag.active
                    Drag.keys: ["kickoff-tab"]
                    Drag.source: tabItem
                    Drag.hotSpot.x: width / 2
                    Drag.hotSpot.y: height / 2
                }

                z: dragArea.drag.active ? 10 : 0
            }
        }
    }

    Kirigami.Heading {
        width: parent.width
        level: 2
        text: i18n("Active Tabs")
        horizontalAlignment: Text.AlignHCenter
    }
    TabRow {
        id: activeRow
        names: configButtons.active
        enabledRow: true
        z: 1
    }
    Kirigami.Heading {
        width: parent.width
        level: 2
        text: i18n("Inactive Tabs")
        horizontalAlignment: Text.AlignHCenter
    }
    TabRow {
        names: configButtons.inactive
        enabledRow: false
    }
}

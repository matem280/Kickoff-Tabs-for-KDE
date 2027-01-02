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

    property Item dragging: null

    readonly property int cellWidth: Kirigami.Units.gridUnit * 6
    readonly property int cellHeight: Kirigami.Units.gridUnit * 5
    readonly property var definitions: ({
        bookmark: { icon: Qt.resolvedUrl("icons/kickoff-tab-bookmark.svg"), text: i18n("Favorites") },
        application: { icon: Qt.resolvedUrl("icons/kickoff-tab-application.svg"), text: i18n("Applications") },
        computer: { icon: Qt.resolvedUrl("icons/kickoff-tab-computer.svg"), text: i18n("Computer") },
        used: { icon: Qt.resolvedUrl("icons/kickoff-tab-used.svg"), text: i18n("History") },
        oftenUsed: { icon: Qt.resolvedUrl("icons/kickoff-tab-oftenUsed.svg"), text: i18n("Often Used") },
        leave: { icon: Qt.resolvedUrl("icons/kickoff-tab-leave.svg"), text: i18n("Leave") },
    })
    readonly property var active: names(true)
    readonly property var inactive: names(false)

    // The tabs of the menu run from right to left in such languages
    readonly property bool mirrored: Application.layoutDirection === Qt.RightToLeft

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
        z: configButtons.dragging === tabRow ? 1 : 0
        property bool enabledRow: true

        // The gap between two tabs that is closest to the pointer, and -1 if nothing would change
        readonly property int gap: {
            if (!dropArea.containsDrag) {
                return -1;
            }
            const x = configButtons.mirrored ? width - dropArea.drag.x : dropArea.drag.x;
            const nearest = Math.max(0, Math.min(names.length, Math.round(x / configButtons.cellWidth)));
            const from = names.indexOf(dropArea.drag.source?.tabName);
            return from >= 0 && (nearest === from || nearest === from + 1) ? -1 : nearest;
        }

        width: configButtons.cellWidth * 6
        height: configButtons.cellHeight
        radius: Kirigami.Units.cornerRadius
        color: dropArea.containsDrag ? Kirigami.Theme.alternateBackgroundColor : "transparent"
        border.width: 1
        border.color: dropArea.containsDrag ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor

        DropArea {
            id: dropArea
            // Also covers half of the space between the rows, so that a tab is always taken by one of them
            anchors.fill: parent
            anchors.topMargin: -Kirigami.Units.gridUnit
            anchors.bottomMargin: -Kirigami.Units.gridUnit
            keys: ["kickoff-tab"]
            onDropped: drop => {
                if (tabRow.gap < 0) {
                    return;
                }
                const from = tabRow.names.indexOf(drop.source.tabName);
                const position = from >= 0 && from < tabRow.gap ? tabRow.gap - 1 : tabRow.gap;
                // Dropping deletes the dragged delegate, so finish the drop event first
                Qt.callLater(configButtons.moveTab, drop.source.tabName, tabRow.enabledRow, position);
            }
        }

        // Shows where the tab will land
        Rectangle {
            readonly property real position: Math.max(0, tabRow.gap) * configButtons.cellWidth
            visible: tabRow.gap >= 0
            x: Math.max(1, Math.min(tabRow.width - width - 1, (configButtons.mirrored ? tabRow.width - position : position) - width / 2))
            z: 5
            width: 3
            height: parent.height
            radius: width / 2
            color: Kirigami.Theme.highlightColor
        }

        Repeater {
            model: tabRow.names

            Item {
                id: cell

                required property string modelData
                required property int index

                x: configButtons.mirrored ? tabRow.width - (index + 1) * configButtons.cellWidth : index * configButtons.cellWidth
                width: configButtons.cellWidth
                height: configButtons.cellHeight

                MouseArea {
                    id: dragArea
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    preventStealing: true
                    drag.target: tabItem
                    // The whole row has to rise above the other one, or the tab would slide under it
                    drag.onActiveChanged: configButtons.dragging = drag.active ? tabRow : null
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

/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2013 2014 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksvg as KSvg
import org.kde.kirigami as Kirigami

// Replaces the TabBar of the removed PlasmaComponents 2
Item {
    id: strip

    property int edge: PlasmaCore.Types.BottomEdge
    property bool vertical: false

    readonly property int count: root.tabs.length
    readonly property int currentIndex: root.tabs.indexOf(root.currentTab)
    readonly property bool mirrored: !vertical && Application.layoutDirection === Qt.RightToLeft
    readonly property real cellWidth: vertical ? width : width / Math.max(1, count)
    readonly property real cellHeight: vertical ? Math.min(Kirigami.Units.gridUnit * 5, height / Math.max(1, count)) : height

    function cellPosition(index) {
        const slot = mirrored ? count - 1 - index : index;
        return slot * (vertical ? cellHeight : cellWidth);
    }

    function indexAt(x, y) {
        if (x < 0 || y < 0 || x >= width || y >= height) {
            return -1;
        }
        const slot = Math.floor(vertical ? y / cellHeight : x / cellWidth);
        if (slot >= count) {
            return -1;
        }
        return mirrored ? count - 1 - slot : slot;
    }

    function activate(index) {
        if (index >= 0 && index < count) {
            root.currentTab = root.tabs[index];
        }
    }

    KSvg.FrameSvgItem {
        imagePath: "widgets/tabbar"
        prefix: {
            switch (strip.edge) {
            case PlasmaCore.Types.TopEdge:
                return "north-active-tab";
            case PlasmaCore.Types.LeftEdge:
                return "west-active-tab";
            case PlasmaCore.Types.RightEdge:
                return "east-active-tab";
            default:
                return "south-active-tab";
            }
        }
        visible: strip.currentIndex >= 0
        x: strip.vertical ? 0 : strip.cellPosition(strip.currentIndex)
        y: strip.vertical ? strip.cellPosition(strip.currentIndex) : 0
        width: strip.cellWidth
        height: strip.cellHeight

        Behavior on x {
            enabled: kickoff.expanded
            NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.InOutQuad }
        }
        Behavior on y {
            enabled: kickoff.expanded
            NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.InOutQuad }
        }
    }

    Repeater {
        model: root.tabs

        KickoffButton {
            required property string modelData
            required property int index
            readonly property var definition: root.tabDefinition(modelData)

            x: strip.vertical ? 0 : strip.cellPosition(index)
            y: strip.vertical ? strip.cellPosition(index) : 0
            width: strip.cellWidth
            height: strip.cellHeight
            iconSource: definition.icon
            text: definition.text
            selected: index === strip.currentIndex
            onTriggered: strip.activate(index)
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent

        property var oldPos: null

        hoverEnabled: Plasmoid.configuration.switchTabsOnHover

        onExited: {
            // Reset so we switch immediately when MouseArea is entered
            // freshly, e.g. from the panel.
            oldPos = null;
            clickTimer.stop();
        }

        onPositionChanged: mouse => {
            // Reject multiple events with the same coordinates that QQuickWindow synthesizes.
            if (oldPos !== null && oldPos.x === mouse.x && oldPos.y === mouse.y) {
                return;
            }

            const index = strip.indexAt(mouse.x, mouse.y);
            if (index < 0) {
                clickTimer.stop();
                return;
            }

            // Switch immediately when MouseArea was freshly entered, e.g. from the panel.
            if (oldPos === null) {
                oldPos = Qt.point(mouse.x, mouse.y);
                clickTimer.stop();
                strip.activate(index);
                return;
            }

            const dx = mouse.x - oldPos.x;
            const dy = mouse.y - oldPos.y;

            // Check Manhattan length against drag distance to get a decent pointer motion vector.
            if (Math.abs(dx) + Math.abs(dy) <= Application.styleHints.startDragDistance) {
                return;
            }

            const from = oldPos;
            oldPos = Qt.point(mouse.x, mouse.y);

            if (index === strip.currentIndex) {
                clickTimer.stop();
                return;
            }

            // Is the pointer heading for the list? Then it only crosses this tab on its way, so
            // wait a little. The timer is aborted if the pointer leaves the tab bar early.
            if (headsForContent(from, dx, dy)) {
                clickTimer.pendingIndex = index;
                clickTimer.restart();
            } else {
                clickTimer.stop();
                strip.activate(index);
            }
        }

        // Whether the motion vector points between the two corners of the tab bar next to the list
        function headsForContent(from, dx, dy) {
            let a, b;
            switch (strip.edge) {
            case PlasmaCore.Types.TopEdge:
                a = Qt.point(0, height);
                b = Qt.point(width, height);
                break;
            case PlasmaCore.Types.LeftEdge:
                a = Qt.point(width, 0);
                b = Qt.point(width, height);
                break;
            case PlasmaCore.Types.RightEdge:
                a = Qt.point(0, 0);
                b = Qt.point(0, height);
                break;
            default:
                a = Qt.point(0, 0);
                b = Qt.point(width, 0);
            }
            const crossA = (a.x - from.x) * dy - (a.y - from.y) * dx;
            const crossB = (b.x - from.x) * dy - (b.y - from.y) * dx;
            const towards = dx * ((a.x + b.x) / 2 - from.x) + dy * ((a.y + b.y) / 2 - from.y);
            return crossA * crossB < 0 && towards > 0;
        }

        onClicked: mouse => {
            clickTimer.stop();
            strip.activate(strip.indexAt(mouse.x, mouse.y));
        }

        Timer {
            id: clickTimer
            property int pendingIndex: -1
            interval: 250
            onTriggered: strip.activate(pendingIndex)
        }
    }
}

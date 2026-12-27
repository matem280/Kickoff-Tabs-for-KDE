/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

FocusScope {
    id: kickoffList

    // Emitted when an item with children was activated
    signal categoryActivated(int index, string title)

    readonly property alias listView: listView
    readonly property alias scrollArea: scrollArea

    // Off in the Applications tab: there the models only group by first letter
    property bool showSections: true

    property alias model: listView.model
    property alias currentIndex: listView.currentIndex
    property alias currentItem: listView.currentItem
    property alias count: listView.count
    property alias move: listView.move
    property alias moveDisplaced: listView.moveDisplaced

    function incrementCurrentIndex() {
        listView.incrementCurrentIndex();
    }

    function decrementCurrentIndex() {
        if (listView.currentIndex < 0) {
            listView.currentIndex = listView.count - 1;
        } else {
            listView.decrementCurrentIndex();
        }
    }

    // Clears the highlight once the pointer has left the whole list
    function pointerLeft() {
        if (!hover.hovered && !root.browsingApplications && !root.searching) {
            listView.currentIndex = -1;
        }
    }

    HoverHandler {
        id: hover
    }

    Connections {
        target: kickoff
        function onExpandedChanged() {
            if (!kickoff.expanded) {
                listView.positionViewAtBeginning();
            }
        }
    }

    PlasmaComponents.ScrollView {
        id: scrollArea

        anchors.fill: parent

        PlasmaComponents.ScrollBar.horizontal.policy: PlasmaComponents.ScrollBar.AlwaysOff

        contentItem: ListView {
            id: listView

            focus: true
            clip: true
            currentIndex: -1
            reuseItems: false

            keyNavigationWraps: true
            boundsBehavior: Flickable.StopAtBounds

            highlight: KickoffHighlight {}
            highlightMoveDuration: 0
            highlightResizeDuration: 0

            delegate: KickoffItem {
                listContainer: kickoffList
            }

            section {
                property: kickoffList.showSections ? "group" : ""
                criteria: ViewSection.FullString
                delegate: SectionDelegate {}
            }
        }
    }
}

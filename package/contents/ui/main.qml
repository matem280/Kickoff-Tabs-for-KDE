/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2013 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2015 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: kickoff

    readonly property bool inPanel: [
        PlasmaCore.Types.TopEdge,
        PlasmaCore.Types.RightEdge,
        PlasmaCore.Types.BottomEdge,
        PlasmaCore.Types.LeftEdge,
    ].includes(Plasmoid.location)
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    // The list item being dragged, used to reorder the favorites
    property Item dragSource: null

    switchWidth: Kirigami.Units.gridUnit * 20
    switchHeight: Kirigami.Units.gridUnit * 30

    Plasmoid.icon: Plasmoid.configuration.icon

    preferredRepresentation: inPanel ? compactRepresentation : null
    fullRepresentation: FullRepresentation {}

    compactRepresentation: MouseArea {
        id: compactRoot

        property bool wasExpanded: false
        readonly property real iconRatio: buttonIcon.implicitWidth > 0 && buttonIcon.implicitHeight > 0
            ? buttonIcon.implicitWidth / buttonIcon.implicitHeight : 1

        implicitWidth: Kirigami.Units.iconSizes.large
        implicitHeight: Kirigami.Units.iconSizes.large

        Layout.minimumWidth: !kickoff.inPanel ? Kirigami.Units.iconSizes.small
            : kickoff.vertical ? -1
            : Math.min(Kirigami.Units.iconSizes.huge, height) * iconRatio
        Layout.maximumWidth: kickoff.inPanel && !kickoff.vertical ? Layout.minimumWidth : -1
        Layout.minimumHeight: !kickoff.inPanel ? Kirigami.Units.iconSizes.small
            : !kickoff.vertical ? -1
            : Math.min(Kirigami.Units.iconSizes.huge, width) / iconRatio
        Layout.maximumHeight: kickoff.inPanel && kickoff.vertical ? Layout.minimumHeight : -1

        hoverEnabled: true

        Accessible.name: Plasmoid.title
        Accessible.role: Accessible.Button

        onPressed: wasExpanded = kickoff.expanded
        onClicked: kickoff.expanded = !wasExpanded

        DropArea {
            id: compactDragArea
            anchors.fill: parent
        }

        Timer {
            interval: 250
            running: compactDragArea.containsDrag
            onTriggered: kickoff.expanded = true
        }

        Kirigami.Icon {
            id: buttonIcon
            anchors.fill: parent
            source: Plasmoid.icon
            fallback: "start-here-kde"
            active: compactRoot.containsMouse || compactDragArea.containsDrag
            roundToIconSize: compactRoot.iconRatio === 1
        }
    }

    Kicker.ProcessRunner {
        id: processRunner
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            visible: Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable
            onTriggered: processRunner.runMenuEditor()
        }
    ]

    Component.onCompleted: Plasmoid.activationTogglesExpanded = true
}

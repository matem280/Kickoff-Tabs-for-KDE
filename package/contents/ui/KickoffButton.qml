/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: button

    property string iconSource
    property alias text: labelElement.text
    property bool selected: false

    signal triggered

    Accessible.role: Accessible.PageTab
    Accessible.name: text
    Accessible.selected: selected
    Accessible.onPressAction: triggered()

    Column {
        spacing: Kirigami.Units.smallSpacing
        anchors {
            margins: Kirigami.Units.smallSpacing
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
        }

        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            // Between the standard 22 and 32 pixel sizes, with icons drawn for exactly this size
            width: Math.round(Kirigami.Units.iconSizes.smallMedium * 28 / 22)
            height: width
            roundToIconSize: false
            isMask: true
            color: Kirigami.Theme.textColor
            source: button.iconSource
        }

        PlasmaComponents.Label {
            id: labelElement
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            font: Kirigami.Theme.smallFont
        }
    }
}

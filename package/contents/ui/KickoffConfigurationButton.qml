/*
    SPDX-FileCopyrightText: 2016 John Salatas <jsalatas@gmail.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: button

    property alias icon: iconElement.source
    property alias text: textElement.text

    Rectangle {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        radius: Kirigami.Units.cornerRadius
        color: Kirigami.Theme.backgroundColor
        border.width: 1
        border.color: Kirigami.Theme.disabledTextColor
    }

    Column {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.largeSpacing * 2

        Kirigami.Icon {
            id: iconElement
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(Kirigami.Units.iconSizes.smallMedium * 28 / 22)
            height: width
            roundToIconSize: false
            isMask: true
            color: Kirigami.Theme.textColor
        }

        QQC2.Label {
            id: textElement
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font: Kirigami.Theme.smallFont
        }
    }
}

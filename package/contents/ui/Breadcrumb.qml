/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Row {
    id: crumbRoot

    property alias text: crumb.text
    property bool isRoot: false

    signal clicked

    Kirigami.Icon {
        anchors.verticalCenter: parent.verticalCenter
        width: Kirigami.Units.iconSizes.small
        height: width
        source: Application.layoutDirection === Qt.RightToLeft ? "go-previous-symbolic" : "go-next-symbolic"
        visible: !crumbRoot.isRoot
    }

    PlasmaComponents.ToolButton {
        id: crumb
        focusPolicy: Qt.NoFocus
        onClicked: crumbRoot.clicked()
    }
}

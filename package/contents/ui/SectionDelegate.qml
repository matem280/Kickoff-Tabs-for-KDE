/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: sectionDelegate

    required property string section

    width: ListView.view ? ListView.view.width : 0
    // Some models leave the group empty, those rows get no heading
    height: section === "" ? 0 : sectionHeading.implicitHeight + Math.round(Kirigami.Units.gridUnit / 4) * 2

    Kirigami.Heading {
        id: sectionHeading
        anchors {
            left: parent.left
            right: parent.right
            leftMargin: Kirigami.Units.gridUnit
            rightMargin: Kirigami.Units.gridUnit
        }
        y: Math.round(Kirigami.Units.gridUnit / 4)
        visible: sectionDelegate.section !== ""
        level: 4
        text: sectionDelegate.section
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
}

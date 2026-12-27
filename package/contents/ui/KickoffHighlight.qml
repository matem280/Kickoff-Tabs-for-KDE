/*
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

Item {
    PlasmaExtras.Highlight {
        anchors {
            fill: parent
            leftMargin: Kirigami.Units.smallSpacing * 4
            rightMargin: Kirigami.Units.smallSpacing * 4
        }
        hovered: true
    }
}

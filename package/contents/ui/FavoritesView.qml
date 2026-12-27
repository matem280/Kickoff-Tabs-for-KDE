/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2016 Jonathan Liu <net147@gmail.com>
    SPDX-FileCopyrightText: 2016 Kai Uwe Broulik <kde@privat.broulik.de>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

BaseView {
    id: favoritesView

    // True while rows glide to their new place, reordering waits for that
    property bool animating: false

    model: root.globalFavorites

    DropArea {
        anchors.fill: parent
        enabled: Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable

        function syncTarget(drag) {
            const source = kickoff.dragSource;
            const list = favoritesView.listView;
            if (favoritesView.animating || !source || source.view !== list) {
                return;
            }

            const pos = mapToItem(list.contentItem, drag.x, drag.y);
            const above = list.itemAt(pos.x, pos.y);

            if (above && above !== source) {
                root.globalFavorites.moveRow(source.itemIndex, above.itemIndex);
                // itemIndex changes directly after moving,
                // we can just set the currentIndex to it then.
                list.currentIndex = source.itemIndex;
            }
        }

        onEntered: drag => syncTarget(drag)
        onPositionChanged: drag => syncTarget(drag)
    }

    Transition {
        id: moveTransition
        SequentialAnimation {
            PropertyAction { target: favoritesView; property: "animating"; value: true }
            NumberAnimation { duration: 130; properties: "x, y"; easing.type: Easing.OutQuad }
            PropertyAction { target: favoritesView; property: "animating"; value: false }
        }
    }

    Component.onCompleted: {
        listView.move = moveTransition;
        listView.moveDisplaced = moveTransition;
    }
}

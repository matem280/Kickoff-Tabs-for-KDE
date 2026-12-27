/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

Item {
    property alias model: baseView.model
    readonly property ListView listView: baseView.listView

    function decrementCurrentIndex() {
        baseView.decrementCurrentIndex();
    }

    function incrementCurrentIndex() {
        baseView.incrementCurrentIndex();
    }

    function activateCurrentIndex() {
        baseView.currentItem?.activate();
    }

    function openContextMenu() {
        baseView.currentItem?.openActionMenu();
    }

    onVisibleChanged: baseView.currentIndex = -1

    KickoffListView {
        id: baseView
        anchors.fill: parent
    }
}

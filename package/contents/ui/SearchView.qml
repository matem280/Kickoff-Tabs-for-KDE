/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

Item {
    id: searchViewContainer

    readonly property ListView listView: searchView.listView

    function decrementCurrentIndex() {
        searchView.decrementCurrentIndex();
    }

    function incrementCurrentIndex() {
        searchView.incrementCurrentIndex();
    }

    function activateCurrentIndex() {
        searchView.currentItem?.activate();
    }

    function openContextMenu() {
        searchView.currentItem?.openActionMenu();
    }

    Kicker.RunnerModel {
        id: runnerModel

        appletInterface: kickoff
        // An empty list means every search plugin enabled in System Settings
        runners: Plasmoid.configuration.useExtraRunners ? [] : [
            "krunner_services", "krunner_systemsettings", "krunner_sessions", "krunner_placesrunner",
            "krunner_powerdevil", "calculator", "unitconverter",
        ]
        mergeResults: true
        favoritesModel: root.globalFavorites
        query: header.query
        onRequestUpdateQuery: query => header.query = query
    }

    Connections {
        target: header
        function onQueryChanged() {
            searchView.currentIndex = 0;
        }
    }

    KickoffListView {
        id: searchView

        anchors.fill: parent
        model: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null

        onCountChanged: {
            if (count > 0 && currentIndex < 0) {
                currentIndex = 0;
            }
        }
        onModelChanged: currentIndex = 0
    }
}

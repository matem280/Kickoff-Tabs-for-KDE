/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2015 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

BaseView {
    model: Kicker.ComputerModel {
        appletInterface: kickoff
        appNameFormat: root.rootModel.appNameFormat
        favoritesModel: root.globalFavorites
        systemApplications: Plasmoid.configuration.systemApplications
    }
}

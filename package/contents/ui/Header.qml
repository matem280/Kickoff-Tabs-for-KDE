/*
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2020 Carl Schwan <carl@carlschwan.eu>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.extras as PlasmaExtras
import org.kde.coreaddons as KCoreAddons
import org.kde.config as KConfig
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as KirigamiComponents

PlasmaExtras.PlasmoidHeading {
    id: header

    property alias query: queryField.text
    readonly property Item input: queryField

    KCoreAddons.KUser {
        id: kuser
    }

    contentItem: Item {
        LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Kirigami.Units.gridUnit
            anchors.rightMargin: Kirigami.Units.gridUnit
            spacing: Kirigami.Units.gridUnit

            KirigamiComponents.AvatarButton {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                Layout.preferredHeight: Kirigami.Units.gridUnit * 3

                name: kuser.fullName || kuser.loginName
                source: kuser.faceIconUrl
                cache: false
                text: i18n("Open user settings")
                enabled: KConfig.KAuthorized.authorizeControlModule("kcm_users")
                focusPolicy: Qt.NoFocus
                onClicked: {
                    KCM.KCMLauncher.openSystemSettings("kcm_users");
                    kickoff.expanded = false;
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(nameLabel.implicitHeight, infoLabel.implicitHeight)

                    // Show the info instead of the user's name when hovering over it
                    HoverHandler {
                        id: nameHover
                    }

                    Kirigami.Heading {
                        id: nameLabel
                        anchors.fill: parent
                        level: 2
                        text: kuser.fullName || kuser.loginName
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignBottom
                        opacity: nameHover.hovered ? 0 : 1
                        Behavior on opacity {
                            NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.InOutQuad }
                        }
                    }

                    Kirigami.Heading {
                        id: infoLabel
                        anchors.fill: parent
                        level: 5
                        text: kuser.os !== "" ? `${kuser.loginName}@${kuser.host} (${kuser.os})` : `${kuser.loginName}@${kuser.host}`
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignBottom
                        opacity: nameHover.hovered ? 1 : 0
                        Behavior on opacity {
                            NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.InOutQuad }
                        }
                    }
                }

                PlasmaExtras.SearchField {
                    id: queryField
                    Layout.fillWidth: true
                    focus: true
                    placeholderText: i18n("Search…")
                    Keys.onPressed: event => root.handleKey(event)
                }
            }
        }
    }
}

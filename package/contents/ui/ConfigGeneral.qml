/*
    SPDX-FileCopyrightText: 2013 David Edmundson <davidedmundson@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.config as KConfig
import org.kde.iconthemes as KIconThemes
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: configRoot

    property string cfg_icon: Plasmoid.configuration.icon
    property alias cfg_switchTabsOnHover: switchTabsOnHoverCheckbox.checked
    property alias cfg_showAppsByName: showApplicationsByNameCheckbox.checked
    property alias cfg_useExtraRunners: useExtraRunners.checked
    property alias cfg_alphaSort: alphaSort.checked
    property var cfg_menuItems: Plasmoid.configuration.menuItems

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.Button {
                id: iconButton

                Kirigami.FormData.label: i18n("Icon:")

                implicitWidth: Kirigami.Units.iconSizes.large + Kirigami.Units.largeSpacing * 2
                implicitHeight: implicitWidth
                Accessible.name: i18n("Change icon")

                onPressed: iconMenu.opened ? iconMenu.close() : iconMenu.open()

                KIconThemes.IconDialog {
                    id: iconDialog
                    onIconNameChanged: iconName => configRoot.cfg_icon = iconName || "start-here-kde"
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.large
                    height: width
                    source: configRoot.cfg_icon
                }

                QQC2.Menu {
                    id: iconMenu

                    y: parent.height

                    QQC2.MenuItem {
                        text: i18n("Choose…")
                        icon.name: "document-open-folder"
                        onClicked: iconDialog.open()
                    }
                    QQC2.MenuItem {
                        text: i18n("Clear Icon")
                        icon.name: "edit-clear"
                        onClicked: configRoot.cfg_icon = "start-here-kde"
                    }
                }
            }

            Item {
                Kirigami.FormData.isSection: true
            }

            QQC2.CheckBox {
                id: switchTabsOnHoverCheckbox
                Kirigami.FormData.label: i18n("General:")
                text: i18n("Switch tabs on hover")
            }

            QQC2.CheckBox {
                id: showApplicationsByNameCheckbox
                text: i18n("Show applications by name")
            }

            QQC2.CheckBox {
                id: useExtraRunners
                text: i18n("Expand search to bookmarks, files and other results")
            }

            QQC2.CheckBox {
                id: alphaSort
                text: i18n("Sort alphabetically")
            }

            QQC2.Button {
                enabled: KConfig.KAuthorized.authorizeControlModule("kcm_plasmasearch")
                icon.name: "settings-configure"
                text: i18n("Configure Search Plugins…")
                onClicked: KCM.KCMLauncher.openSystemSettings("kcm_plasmasearch")
            }
        }

        ConfigButtons {
            Layout.alignment: Qt.AlignHCenter
            menuItems: configRoot.cfg_menuItems
            onEdited: items => configRoot.cfg_menuItems = items
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18n("Drag tabs between the boxes to show/hide them, or reorder the visible tabs by dragging.")
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
        }
    }
}

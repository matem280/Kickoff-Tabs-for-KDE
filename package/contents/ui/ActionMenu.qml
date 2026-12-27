/*
    SPDX-FileCopyrightText: 2013 Aurélien Gâteau <agateau@kde.org>
    SPDX-FileCopyrightText: 2014-2015 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.extras as PlasmaExtras

Item {
    id: root

    property Item visualParent
    property QtObject menu: null

    signal actionClicked(string actionId, var actionArgument)

    visible: false

    function open(actionList, x, y) {
        menu?.destroy();
        menu = contextMenuComponent.createObject(root, { visualParent: root.visualParent });
        fillMenu(menu, actionList);

        if (x !== undefined && y !== undefined) {
            menu.open(x, y);
        } else {
            menu.openRelative();
        }
    }

    function fillMenu(menu, items) {
        for (const actionItem of items) {
            const item = menuItemComponent.createObject(menu, { actionItem });
            menu.addMenuItem(item);
            if (actionItem.subActions) {
                const subMenu = contextMenuComponent.createObject(item, { visualParent: item.action });
                fillMenu(subMenu, actionItem.subActions);
            }
        }
    }

    Component {
        id: contextMenuComponent

        PlasmaExtras.Menu {
            placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        }
    }

    Component {
        id: menuItemComponent

        PlasmaExtras.MenuItem {
            property var actionItem

            text: actionItem.text ?? ""
            enabled: actionItem.type !== "title" && (actionItem.enabled ?? true)
            separator: actionItem.type === "separator"
            section: actionItem.type === "title"
            icon: actionItem.icon ?? null
            checkable: actionItem.checkable ?? false
            checked: actionItem.checked ?? false

            onClicked: {
                if (!actionItem.subActions) {
                    root.actionClicked(actionItem.actionId, actionItem.actionArgument);
                }
            }
        }
    }
}

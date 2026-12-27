/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.ksvg as KSvg
import org.kde.kirigami as Kirigami

import "code/tools.js" as Tools

Item {
    id: listItem

    required property var model
    required property int index
    required property Item listContainer

    readonly property ListView view: ListView.view
    readonly property int itemIndex: index
    readonly property string url: model.url ?? ""
    readonly property var decoration: model.decoration ?? ""
    readonly property bool hasChildren: model.hasChildren ?? false
    readonly property bool isCurrent: ListView.isCurrentItem
    readonly property bool hasActionList: (model.favoriteId ?? null) !== null || model.hasActionList === true

    enabled: !model.disabled

    width: view ? view.width : 0
    height: (Kirigami.Units.smallSpacing * 2)
        + Math.max(elementIcon.height, titleElement.implicitHeight + (subTitleElement.visible ? subTitleElement.implicitHeight : 0))

    Accessible.role: Accessible.ListItem
    Accessible.name: titleElement.text
    Accessible.description: subTitleElement.text
    Accessible.onPressAction: activate()

    function activate() {
        if (hasChildren) {
            listContainer.categoryActivated(index, model.display);
        } else {
            view.model.trigger(index, "", null);
            kickoff.expanded = false;
        }
    }

    function openActionMenu(x, y) {
        if (!hasActionList) {
            return;
        }
        const actions = Tools.actionsForItem(i18n, model.actionList, view.model.favoritesModel, model.favoriteId);
        if (actions.length > 0) {
            actionMenu.open(actions, x, y);
        }
    }

    ActionMenu {
        id: actionMenu
        visualParent: listItem

        onActionClicked: (actionId, actionArgument) => {
            if (Tools.triggerAction(listItem.view.model, listItem.index, actionId, actionArgument) === true) {
                kickoff.expanded = false;
            }
        }
    }

    Kirigami.Icon {
        id: elementIcon

        anchors {
            left: parent.left
            leftMargin: Kirigami.Units.smallSpacing * 6
            verticalCenter: parent.verticalCenter
        }
        width: Kirigami.Units.iconSizes.medium
        height: width

        animated: false
        source: listItem.decoration
    }

    PlasmaComponents.Label {
        id: titleElement

        y: Math.round((parent.height - implicitHeight - (subTitleElement.visible ? subTitleElement.implicitHeight : 0)) / 2)
        anchors {
            left: elementIcon.right
            right: arrow.left
            leftMargin: Kirigami.Units.smallSpacing * 4
            rightMargin: Kirigami.Units.smallSpacing * 6
        }
        height: implicitHeight
        text: listItem.model.display ?? ""
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
        horizontalAlignment: Text.AlignLeft
    }

    PlasmaComponents.Label {
        id: subTitleElement

        anchors {
            left: titleElement.left
            right: titleElement.right
            top: titleElement.bottom
        }
        height: implicitHeight
        visible: text !== "" && text !== titleElement.text

        text: listItem.model.description ?? ""
        textFormat: Text.PlainText
        opacity: listItem.isCurrent ? 0.8 : 0.6
        font: Kirigami.Theme.smallFont
        elide: Text.ElideMiddle
        maximumLineCount: 1
        horizontalAlignment: Text.AlignLeft
    }

    KSvg.SvgItem {
        id: arrow

        anchors {
            right: parent.right
            rightMargin: Kirigami.Units.smallSpacing * 6
            verticalCenter: parent.verticalCenter
        }

        width: visible ? Kirigami.Units.iconSizes.small : 0
        height: width

        visible: listItem.hasChildren
        opacity: listItem.isCurrent ? 1.0 : 0.4

        imagePath: "widgets/arrows"
        elementId: Application.layoutDirection === Qt.RightToLeft ? "left-arrow" : "right-arrow"
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent

        property real pressX: -1
        property real pressY: -1
        property bool tapAndHold: false
        property bool dragged: false

        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        function reset() {
            pressX = -1;
            pressY = -1;
            tapAndHold = false;
            preventStealing = false;
        }

        function select(mouse) {
            const pos = mapToItem(null, mouse.x, mouse.y);
            const last = root.lastPointer;
            root.lastPointer = pos;
            if (last !== null && (pos.x !== last.x || pos.y !== last.y)) {
                listItem.view.currentIndex = listItem.index;
            }
        }

        onPressed: mouse => {
            listItem.view.currentIndex = listItem.index;
            dragged = false;
            if (mouse.button === Qt.RightButton) {
                listItem.openActionMenu(mouse.x, mouse.y);
                return;
            }
            pressX = mouse.x;
            pressY = mouse.y;
            // A mouse drags the item, a finger scrolls the list
            preventStealing = mouse.source === Qt.MouseEventNotSynthesized;
        }

        onPositionChanged: mouse => {
            select(mouse);

            const mayDrag = mouse.source === Qt.MouseEventNotSynthesized || tapAndHold;
            if (mayDrag && pressX !== -1 && listItem.url !== ""
                && dragHelper.isDrag(pressX, pressY, mouse.x, mouse.y)) {
                dragged = true;
                kickoff.dragSource = listItem;
                dragHelper.dragIconSize = tapAndHold ? Kirigami.Units.iconSizes.huge : Kirigami.Units.iconSizes.medium;
                dragHelper.startDrag(kickoff, listItem.url,
                    typeof listItem.decoration === "string" ? listItem.decoration : "");
                reset();
            }
        }

        onPressAndHold: mouse => {
            if (mouse.button === Qt.LeftButton && mouse.source !== Qt.MouseEventNotSynthesized) {
                tapAndHold = true;
                preventStealing = true;
            }
        }

        onReleased: mouse => {
            if (tapAndHold) {
                listItem.openActionMenu(mouse.x, mouse.y);
                dragged = true; // not a click
            }
            reset();
        }
        onCanceled: reset()

        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton && !dragged) {
                listItem.activate();
            }
        }

        onContainsMouseChanged: {
            if (containsMouse) {
                select({ x: mouseX, y: mouseY });
            } else if (!pressed && listItem.view && listItem.view.currentIndex === listItem.index) {
                // Leaving the list with the pointer clears the highlight, moving with the keyboard doesn't
                Qt.callLater(listItem.listContainer.pointerLeft);
            }
        }
    }
}

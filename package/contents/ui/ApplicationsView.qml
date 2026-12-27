/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2015-2018 Eike Hein <hein@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: appViewContainer

    readonly property ListView listView: applicationsView.listView

    // The opened categories from the outermost to the innermost: [{ text, model }]
    property var crumbs: []

    function decrementCurrentIndex() {
        applicationsView.decrementCurrentIndex();
    }

    function incrementCurrentIndex() {
        applicationsView.incrementCurrentIndex();
    }

    // Right only opens categories, Enter also launches applications
    function activateCurrentIndex(launch) {
        const item = applicationsView.currentItem;
        if (item && (item.hasChildren || launch)) {
            item.activate();
        }
    }

    function openContextMenu() {
        applicationsView.currentItem?.openActionMenu();
    }

    // Goes up one level. Returns false if already at the top.
    function deactivateCurrentIndex() {
        if (crumbs.length === 0) {
            return false;
        }
        goToDepth(crumbs.length - 1);
        return true;
    }

    function goToDepth(depth) {
        if (slide.running || depth >= crumbs.length) {
            return;
        }
        const leftModel = crumbs[depth].model;
        const target = depth === 0 ? root.rootModel : crumbs[depth - 1].model;
        slide.start(applicationsView.width, () => {
            crumbs = crumbs.slice(0, depth);
            applicationsView.model = target;
            const row = target.rowForModel(leftModel);
            applicationsView.currentIndex = row;
            listView.positionViewAtIndex(row, ListView.Center);
        });
    }

    function openCategory(index, title) {
        const child = applicationsView.model.modelForRow(index);
        if (slide.running || !child) {
            return;
        }
        const byKeyboard = root.browsingApplications;
        slide.start(-applicationsView.width, () => {
            crumbs = crumbs.concat([{ text: title, model: child }]);
            applicationsView.model = child;
            applicationsView.currentIndex = byKeyboard ? 0 : -1;
            listView.positionViewAtBeginning();
        });
    }

    function reset() {
        slide.abort();
        crumbs = [];
        applicationsView.model = root.rootModel;
        applicationsView.currentIndex = -1;
    }

    Connections {
        target: root.rootModel
        // The menu was rebuilt, e.g. after installing an application: the open category models are gone
        function onCleared() {
            appViewContainer.reset();
            if (kickoff.expanded) {
                updatedLabelTimer.restart();
            }
        }
    }

    Connections {
        target: kickoff
        function onExpandedChanged() {
            if (!kickoff.expanded) {
                appViewContainer.reset();
            }
        }
    }

    Flickable {
        id: breadcrumbFlickable

        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            leftMargin: Kirigami.Units.smallSpacing
            rightMargin: Kirigami.Units.smallSpacing
        }
        height: breadcrumbs.height
        contentWidth: breadcrumbs.width
        contentHeight: height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        opacity: updatedLabelTimer.running ? 0.3 : 1

        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.longDuration } }

        // Keep the innermost category in sight
        function showLast() {
            contentX = Math.max(0, contentWidth - width);
        }
        onContentWidthChanged: showLast()
        onWidthChanged: showLast()

        Row {
            id: breadcrumbs

            Breadcrumb {
                text: i18n("All Applications")
                isRoot: true
                enabled: appViewContainer.crumbs.length > 0
                onClicked: appViewContainer.goToDepth(0)
            }

            Repeater {
                model: appViewContainer.crumbs

                Breadcrumb {
                    required property var modelData
                    required property int index

                    text: modelData.text
                    enabled: index < appViewContainer.crumbs.length - 1
                    onClicked: appViewContainer.goToDepth(index + 1)
                }
            }
        }
    }

    KickoffListView {
        id: applicationsView

        y: breadcrumbFlickable.height
        width: parent.width
        height: parent.height - y

        showSections: false
        model: root.rootModel
        onCategoryActivated: (index, title) => appViewContainer.openCategory(index, title)
    }

    // Slides the list out, swaps the model, then puts the list back in place
    SequentialAnimation {
        id: slide

        property real targetX: 0
        property var swap: null

        function start(x, callback) {
            targetX = x;
            swap = callback;
            restart();
        }

        function abort() {
            swap = null;
            stop();
            applicationsView.x = 0;
            applicationsView.opacity = 1;
        }

        ParallelAnimation {
            NumberAnimation {
                target: applicationsView
                property: "x"
                to: slide.targetX
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InQuad
            }
            NumberAnimation {
                target: applicationsView
                property: "opacity"
                to: 0
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InQuad
            }
        }
        ScriptAction {
            script: {
                const callback = slide.swap;
                slide.swap = null;
                if (callback) {
                    callback();
                }
                applicationsView.x = 0;
                applicationsView.opacity = 1;
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.BackButton
        onClicked: appViewContainer.deactivateCurrentIndex()
    }

    Timer {
        id: updatedLabelTimer
        interval: 1500
    }

    PlasmaComponents.Label {
        anchors.centerIn: parent
        text: i18n("Applications updated.")
        opacity: updatedLabelTimer.running ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }
}

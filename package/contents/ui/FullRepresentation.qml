/*
    SPDX-FileCopyrightText: 2011 Martin Gräßlin <mgraesslin@kde.org>
    SPDX-FileCopyrightText: 2012 Gregor Taetzner <gregor@freenet.de>
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2013 2014 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker
import org.kde.ksvg as KSvg
import org.kde.kirigami as Kirigami

Item {
    id: root

    // Six tabs need more room for their names
    readonly property int popupWidth: Kirigami.Units.gridUnit * (verticalTabs ? 26 : Math.max(26, tabs.length * 4.8))
    readonly property int popupHeight: Kirigami.Units.gridUnit * 34

    Layout.minimumWidth: popupWidth
    Layout.maximumWidth: popupWidth
    Layout.preferredWidth: popupWidth
    Layout.minimumHeight: popupHeight
    Layout.maximumHeight: popupHeight
    Layout.preferredHeight: popupHeight
    implicitWidth: popupWidth
    implicitHeight: popupHeight

    readonly property bool searching: header.query !== ""

    // Last pointer position in window coordinates, null if unknown. Lets the lists tell a real
    // pointer movement from items appearing or scrolling underneath a resting pointer.
    property var lastPointer: null

    // Names of the visible tabs, in order
    readonly property var tabs: {
        const result = [];
        for (const entry of Plasmoid.configuration.menuItems) {
            const [name, enabled] = entry.split(":");
            if (enabled === "t" && name in pages) {
                result.push(name);
            }
        }
        return result.length > 0 ? result : ["bookmark"];
    }
    property string currentTab: "bookmark"

    // True once the user started moving inside the Applications tab with the keyboard.
    // Left/Right then walk the categories instead of switching tabs.
    property bool browsingApplications: false

    readonly property var pages: ({
        bookmark: favoritesPage,
        application: applicationsPage,
        computer: systemPage,
        used: recentlyUsedPage,
        oftenUsed: oftenUsedPage,
        leave: leavePage,
    })
    readonly property Item currentPage: searching ? searchPage : pages[currentTab]
    readonly property Item currentView: currentPage instanceof Loader ? currentPage.item : currentPage

    property alias globalFavorites: rootModelFavorites
    property alias rootModel: rootModel

    // --- geometry. The tabs sit next to the panel, the header on the opposite side.
    readonly property int edge: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.LeftEdge:
        case PlasmaCore.Types.TopEdge:
        case PlasmaCore.Types.RightEdge:
            return Plasmoid.location;
        default:
            return PlasmaCore.Types.BottomEdge;
        }
    }
    readonly property bool verticalTabs: edge === PlasmaCore.Types.LeftEdge || edge === PlasmaCore.Types.RightEdge
    readonly property bool headerOnTop: edge === PlasmaCore.Types.BottomEdge
    readonly property bool tabsVisible: !searching && tabs.length > 1

    property real tabExtent: tabsVisible ? Kirigami.Units.gridUnit * 5 : 0
    Behavior on tabExtent {
        enabled: kickoff.expanded
        NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.InQuad }
    }

    // The original layout already followed the physical panel edge in right-to-left locales
    LayoutMirroring.enabled: false

    function switchToInitial() {
        currentTab = tabs[0];
        browsingApplications = false;
        header.query = "";
    }

    function switchTab(delta) {
        const next = tabs.indexOf(currentTab) + delta;
        if (next >= 0 && next < tabs.length) {
            currentTab = tabs[next];
        }
    }

    function tabDefinition(name) {
        switch (name) {
        case "bookmark":
            return { icon: Qt.resolvedUrl("icons/kickoff-tab-bookmark.svg"), text: i18n("Favorites") };
        case "application":
            return { icon: Qt.resolvedUrl("icons/kickoff-tab-application.svg"), text: i18n("Applications") };
        case "computer":
            return { icon: Qt.resolvedUrl(lidDetector.item?.hasLid ? "icons/kickoff-tab-laptop.svg" : "icons/kickoff-tab-computer.svg"), text: i18n("Computer") };
        case "used":
            return { icon: Qt.resolvedUrl("icons/kickoff-tab-used.svg"), text: i18n("History") };
        case "oftenUsed":
            return { icon: Qt.resolvedUrl("icons/kickoff-tab-oftenUsed.svg"), text: i18n("Often Used") };
        case "leave":
            return { icon: Qt.resolvedUrl("icons/kickoff-tab-leave.svg"), text: i18n("Leave") };
        }
        return { icon: "", text: "" };
    }

    function handleKey(event) {
        const onApplications = !searching && currentTab === "application";
        const back = Application.layoutDirection === Qt.RightToLeft ? Qt.Key_Right : Qt.Key_Left;
        const forward = back === Qt.Key_Left ? Qt.Key_Right : Qt.Key_Left;

        switch (event.key) {
        case Qt.Key_Up:
        case Qt.Key_Down:
            if (event.modifiers & ~Qt.KeypadModifier) {
                return;
            }
            if (onApplications) {
                browsingApplications = true;
            }
            if (event.key === Qt.Key_Up) {
                currentView?.decrementCurrentIndex();
            } else {
                currentView?.incrementCurrentIndex();
            }
            break;
        case back:
            if (searching) {
                return; // moves the text cursor
            }
            if (!onApplications || !browsingApplications) {
                switchTab(-1);
            } else if (!currentView.deactivateCurrentIndex()) {
                browsingApplications = false;
            }
            break;
        case forward:
            if (searching) {
                return;
            }
            if (onApplications && browsingApplications) {
                currentView.activateCurrentIndex(false);
            } else {
                switchTab(1);
            }
            break;
        case Qt.Key_Tab:
        case Qt.Key_Backtab:
            if (searching) {
                return;
            }
            if (onApplications) {
                browsingApplications = !browsingApplications;
            } else {
                switchTab(event.key === Qt.Key_Tab ? 1 : -1);
            }
            break;
        case Qt.Key_Enter:
        case Qt.Key_Return:
            currentView?.activateCurrentIndex(true);
            break;
        case Qt.Key_Escape:
            if (searching) {
                header.query = "";
            } else {
                kickoff.expanded = false;
            }
            break;
        case Qt.Key_Menu:
            currentView?.openContextMenu();
            break;
        default:
            return;
        }
        event.accepted = true;
    }

    onTabsChanged: {
        if (!tabs.includes(currentTab)) {
            currentTab = tabs[0];
        }
    }
    onCurrentTabChanged: {
        browsingApplications = false;
        header.input.forceActiveFocus();
    }

    focus: true
    onActiveFocusChanged: {
        if (activeFocus) {
            header.input.forceActiveFocus();
        }
    }
    Keys.onPressed: event => {
        handleKey(event);
        if (!event.accepted && !header.input.activeFocus) {
            header.input.forceActiveFocus();
            if (event.text.trim() !== "" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier))) {
                header.query += event.text;
                event.accepted = true;
            }
        }
    }

    Connections {
        target: kickoff
        function onExpandedChanged() {
            root.lastPointer = null;
            if (kickoff.expanded) {
                header.input.forceActiveFocus();
            } else {
                root.switchToInitial();
            }
        }
    }

    Component.onCompleted: {
        switchToInitial();
        header.input.forceActiveFocus();
    }

    Kicker.DragHelper {
        id: dragHelper
        dragIconSize: Kirigami.Units.iconSizes.medium
        onDropped: {
            kickoff.dragSource = null;
            root.lastPointer = null;
        }
    }

    Kicker.AppsModel {
        id: rootModel

        autoPopulate: false

        appletInterface: kickoff

        appNameFormat: Plasmoid.configuration.showAppsByName ? 0 : 1
        flat: false
        sorted: Plasmoid.configuration.alphaSort
        showSeparators: false
        showTopLevelItems: true

        favoritesModel: Kicker.KAStatsFavoritesModel {
            id: rootModelFavorites
        }

        Component.onCompleted: {
            rootModelFavorites.initForClient("studio.hassel.kickofftabs.favorites.instance-" + Plasmoid.id);

            if (!Plasmoid.configuration.favoritesPortedToKAstats) {
                if (rootModelFavorites.count < 1) {
                    rootModelFavorites.portOldFavorites(Plasmoid.configuration.favorites);
                }
                Plasmoid.configuration.favoritesPortedToKAstats = true;
            }

            rootModel.refresh();
        }
    }

    // Kept in its own file: if a later Plasma drops the module it needs, only the laptop icon is lost
    Loader {
        id: lidDetector
        source: "LidDetector.qml"
    }

    Header {
        id: header

        x: 0
        y: root.headerOnTop ? 0 : root.height - height
        width: root.width
        height: Kirigami.Units.gridUnit * 5
        position: root.headerOnTop ? T.ToolBar.Header : T.ToolBar.Footer
    }

    Item {
        id: mainArea

        x: root.edge === PlasmaCore.Types.LeftEdge ? tabBar.width : 0
        y: root.headerOnTop ? header.height
            : root.edge === PlasmaCore.Types.TopEdge ? tabBar.height + Kirigami.Units.smallSpacing : 0
        width: root.width - (root.verticalTabs ? tabBar.width : 0)
        height: root.height - header.height - (root.verticalTabs ? 0 : tabBar.height)
            - (root.edge === PlasmaCore.Types.TopEdge ? Kirigami.Units.smallSpacing : 0)
        clip: true

        LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        FavoritesView {
            id: favoritesPage
            anchors.fill: parent
            anchors.topMargin: Kirigami.Units.largeSpacing
            visible: root.currentPage === this
        }

        component PageLoader: Loader {
            anchors.fill: parent
            // Load on first use, then keep it
            property bool wanted: false
            visible: root.currentPage === this
            onVisibleChanged: if (visible) { wanted = true; }
            active: wanted || root.currentPage === this
        }

        PageLoader {
            id: applicationsPage
            source: "ApplicationsView.qml"
        }
        PageLoader {
            id: systemPage
            source: "ComputerView.qml"
        }
        PageLoader {
            id: recentlyUsedPage
            source: "RecentlyUsedView.qml"
        }
        PageLoader {
            id: oftenUsedPage
            source: "OftenUsedView.qml"
        }
        PageLoader {
            id: leavePage
            source: "LeaveView.qml"
        }
        PageLoader {
            id: searchPage
            source: "SearchView.qml"
        }
    }

    TabStrip {
        id: tabBar

        x: root.edge === PlasmaCore.Types.RightEdge ? root.width - width : 0
        y: root.headerOnTop ? root.height - height : 0
        width: root.verticalTabs ? root.tabExtent : root.width
        height: root.verticalTabs ? root.height - header.height : root.tabExtent
        opacity: root.tabsVisible ? 1 : 0
        clip: true

        edge: root.edge
        vertical: root.verticalTabs
        enabled: root.tabsVisible
    }

    KSvg.SvgItem {
        id: tabBarSeparator

        visible: tabBar.opacity > 0
        elementId: root.verticalTabs ? "vertical-line" : "horizontal-line"
        svg: KSvg.Svg {
            id: lineSvg
            imagePath: "widgets/line"
        }
        width: root.verticalTabs ? Math.max(1, lineSvg.elementSize("vertical-line").width) : root.width
        height: root.verticalTabs ? tabBar.height : Math.max(1, lineSvg.elementSize("horizontal-line").height)
        x: root.edge === PlasmaCore.Types.LeftEdge ? tabBar.width
            : root.edge === PlasmaCore.Types.RightEdge ? tabBar.x - width : 0
        y: root.edge === PlasmaCore.Types.TopEdge ? tabBar.height
            : root.verticalTabs ? 0 : tabBar.y - height
    }
}

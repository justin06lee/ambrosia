import QtQuick
import QtQuick.Effects
import Ambrosia

// macOS 27.3 Golden Gate Finder View ▸ Show All Tabs (⇧⌘\) grid overview:
// displays every open tab in the window as a rounded Finder preview card
// reflecting its actual view mode (Icons, List, Columns, Gallery) and path,
// with click/keyboard selection, per-card close button, and a "+ New Tab" card.
Rectangle {
    id: overview
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var finder
    property var tabItems: []
    property int currentIndex: 0
    property int highlightedIndex: 0
    property bool open: false

    signal tabChosen(int index)
    signal tabClosed(int index)
    signal newTabRequested()
    signal dismissed()

    readonly property color bgColor: Theme.dark ? "#201f1f" : "#f3f3f3"
    readonly property color barBg: Theme.dark ? "#292828" : "#fafafa"
    readonly property color barRule: Theme.dark ? "#3b3939" : "#e3e3e3"
    readonly property color cardBg: Theme.dark ? "#2d2c2b" : "#ffffff"
    readonly property color cardHeadBg: Theme.dark ? "#353333" : "#f6f6f6"
    readonly property color cardRim: Theme.dark ? "#474645" : "#dcdcdc"
    readonly property color cardPreviewBg: Theme.dark ? "#242222" : "#ffffff"
    readonly property color cardSideBg: Theme.dark ? "#2c2927" : "#f1f0ef"
    readonly property color accentRing: Theme.accentName === "blue" ? (Theme.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg
    readonly property color inkPrimary: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color inkSecondary: Theme.dark ? "#a5a4a4" : "#6e6e6e"
    readonly property color btnBg: Theme.dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: Theme.dark ? "#464444" : "#dadada"
    readonly property color inkControl: Theme.dark ? "#e5e5e5" : "#222222"

    function shortPath(u) {
        if (!u) return "";
        var s = String(u);
        if (s.indexOf("file://") === 0) {
            try { s = decodeURIComponent(s.slice(7)); } catch (e) { s = s.slice(7); }
        }
        s = s.replace(/^\/home\/[^\/]+/, "~").replace(/^\/Users\/[^\/]+/, "~");
        return s;
    }

    function viewLabel(v) {
        if (v === "list") return qsTr("List");
        if (v === "column") return qsTr("Columns");
        if (v === "gallery") return qsTr("Gallery");
        return qsTr("Icons");
    }

    function showTabs(items, activeIdx) {
        tabItems = items || [];
        currentIndex = Math.max(0, Math.min(activeIdx || 0, Math.max(0, tabItems.length - 1)));
        highlightedIndex = currentIndex;
        open = true;
        overview.forceActiveFocus();
    }

    function closeOverview() {
        open = false;
        dismissed();
    }

    visible: open
    focus: open
    color: bgColor
    radius: Finder.windowRadius !== undefined ? Finder.windowRadius : 16
    clip: true

    // Swallow background pointer events while Tab Overview is open.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: overview.closeOverview()
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } overview.closeOverview(); }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (highlightedIndex >= 0 && highlightedIndex < tabItems.length) {
            overview.open = false;
            overview.tabChosen(highlightedIndex);
        }
    }
    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (highlightedIndex >= 0 && highlightedIndex < tabItems.length) {
            overview.open = false;
            overview.tabChosen(highlightedIndex);
        }
    }
    Keys.onSpacePressed: {
        if (highlightedIndex >= 0 && highlightedIndex < tabItems.length) {
            overview.open = false;
            overview.tabChosen(highlightedIndex);
        }
    }
    Keys.onLeftPressed: {
        if (tabItems.length > 0) {
            const base = highlightedIndex < 0 ? 0 : highlightedIndex;
            highlightedIndex = (base - 1 + tabItems.length) % tabItems.length;
        }
    }
    Keys.onRightPressed: {
        if (tabItems.length > 0) {
            const base = highlightedIndex < 0 ? -1 : highlightedIndex;
            highlightedIndex = (base + 1) % tabItems.length;
        }
    }
    Keys.onUpPressed: {
        if (tabItems.length > 0) {
            const cols = Math.max(1, Math.floor((scroller.width - 28) / 244));
            const base = highlightedIndex < 0 ? 0 : highlightedIndex;
            highlightedIndex = Math.max(0, base - cols);
        }
    }
    Keys.onDownPressed: {
        if (tabItems.length > 0) {
            const cols = Math.max(1, Math.floor((scroller.width - 28) / 244));
            const base = highlightedIndex < 0 ? 0 : highlightedIndex;
            highlightedIndex = Math.min(tabItems.length - 1, base + cols);
        }
    }
    Keys.onPressed: (event) => {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && event.key === Qt.Key_Period) {
            event.accepted = true;
            overview.closeOverview();
        } else if (cmd && event.key === Qt.Key_T) {
            event.accepted = true;
            overview.open = false;
            overview.newTabRequested();
        } else if (cmd && event.key === Qt.Key_W && tabItems.length > 1) {
            event.accepted = true;
            overview.tabClosed(highlightedIndex);
        } else if (cmd && (event.modifiers & Qt.ShiftModifier)
            && (event.key === Qt.Key_Backslash || event.key === Qt.Key_Bar)) {
            event.accepted = true;
            overview.closeOverview();
        } else if ((event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) && tabItems.length > 1) {
            event.accepted = true;
            overview.tabClosed(highlightedIndex);
        }
    }

    // Header strip (52pt tall, matching Finder toolbar height)
    Rectangle {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 52
        color: overview.barBg

        MouseArea { anchors.fill: parent }

        Column {
            anchors.centerIn: parent
            spacing: 1
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Tab Overview")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                color: overview.inkPrimary
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: overview.tabItems.length === 1 ? qsTr("1 Tab") : qsTr("%1 Tabs").arg(overview.tabItems.length)
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: overview.inkSecondary
            }
        }

        // Top-right "+" new tab button & "Done" button
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Rectangle {
                width: 28
                height: 24
                radius: 6
                color: addTopMa.pressed ? overview.btnPress : overview.btnBg
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("New Tab")
                Text {
                    anchors.centerIn: parent
                    text: "+"
                    font.family: Theme.uiFont
                    font.pixelSize: 16
                    color: overview.inkControl
                }
                MouseArea {
                    id: addTopMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        overview.open = false;
                        overview.newTabRequested();
                    }
                }
            }

            Rectangle {
                width: 58
                height: 24
                radius: 6
                color: doneMa.pressed ? overview.btnPress : overview.btnBg
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Done")
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Done")
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: overview.inkControl
                }
                MouseArea {
                    id: doneMa
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: overview.closeOverview()
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: overview.barRule
        }
    }

    // Scrollable grid of tab cards + final "+ New Tab" card
    Flickable {
        id: scroller
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        contentWidth: width
        contentHeight: flowWrap.implicitHeight + 48
        clip: true

        Flow {
            id: flowWrap
            x: Math.max(24, Math.floor((scroller.width - Math.min(overview.tabItems.length + 1, Math.max(1, Math.floor((scroller.width - 28) / 244))) * 244 + 20) / 2))
            y: 24
            width: Math.max(224, scroller.width - x * 2 + 4)
            spacing: 20

            Repeater {
                model: overview.tabItems

                Item {
                    id: tabCardWrap
                    required property var modelData
                    required property int index
                    readonly property bool isActive: index === overview.highlightedIndex
                    readonly property string viewKind: modelData.view || "icon"
                    width: 224
                    height: 156

                    Rectangle {
                        id: cardRect
                        anchors.fill: parent
                        radius: 12
                        color: overview.cardBg

                        layer.enabled: true
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowColor: "black"
                            shadowOpacity: Theme.dark ? 0.36 : 0.14
                            shadowBlur: 0.7
                            shadowVerticalOffset: 4
                            blurMax: 24
                        }

                        // Card mini titlebar
                        Rectangle {
                            id: cardHead
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 30
                            topLeftRadius: 12
                            topRightRadius: 12
                            color: overview.cardHeadBg

                            // Subtle 3-dot traffic light motif
                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4
                                Repeater {
                                    model: tabCardWrap.isActive ? ["#ff5f57", "#febc2e", "#28c840"] : [Theme.dark ? "#545252" : "#d0d0d0", Theme.dark ? "#545252" : "#d0d0d0", Theme.dark ? "#545252" : "#d0d0d0"]
                                    Rectangle {
                                        required property string modelData
                                        width: 6
                                        height: 6
                                        radius: 3
                                        color: modelData
                                    }
                                }
                            }

                            // Tab title
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 42
                                anchors.right: parent.right
                                anchors.rightMargin: overview.tabItems.length > 1 ? 26 : 10
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                textFormat: Text.PlainText
                                text: tabCardWrap.modelData.name || qsTr("Folder")
                                elide: Text.ElideRight
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: overview.inkPrimary
                            }

                            // Close tab button (visible when >1 tab)
                            Rectangle {
                                visible: overview.tabItems.length > 1
                                width: 16
                                height: 16
                                radius: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                color: closeCardMa.containsMouse ? (Theme.dark ? "#5a5858" : "#d8d8d8") : (Theme.dark ? "#444242" : "#e6e6e6")

                                Text {
                                    anchors.centerIn: parent
                                    text: "×"
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    color: overview.inkControl
                                }

                                MouseArea {
                                    id: closeCardMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: (mouse) => {
                                        mouse.accepted = true;
                                        overview.tabClosed(tabCardWrap.index);
                                    }
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: overview.barRule
                            }
                        }

                        // Mini Finder body preview (sidebar + view-mode thumbnail)
                        Item {
                            anchors.top: cardHead.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: cardFoot.top

                            // Mini sidebar
                            Rectangle {
                                id: miniSide
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                width: 46
                                color: overview.cardSideBg

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 7
                                    y: 8
                                    spacing: 6
                                    Repeater {
                                        model: [28, 32, 24, 30, 22]
                                        Rectangle {
                                            required property int modelData
                                            width: modelData
                                            height: 4
                                            radius: 2
                                            color: Theme.dark ? "#54504d" : "#d2d0ce"
                                        }
                                    }
                                }

                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.bottom: parent.bottom
                                    anchors.right: parent.right
                                    width: 1
                                    color: overview.barRule
                                }
                            }

                            // Mini content area matching the tab's view mode
                            Rectangle {
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.left: miniSide.right
                                anchors.right: parent.right
                                color: overview.cardPreviewBg

                                // Icon view miniature: 4x2 blue folder/doc grid
                                Grid {
                                    visible: tabCardWrap.viewKind === "icon"
                                    anchors.centerIn: parent
                                    columns: 4
                                    rowSpacing: 10
                                    columnSpacing: 14
                                    Repeater {
                                        model: 8
                                        Column {
                                            required property int index
                                            spacing: 3
                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: 20
                                                height: 16
                                                radius: 3
                                                color: index < 4 ? (Theme.dark ? "#3a8ee6" : "#56a8f5") : (Theme.dark ? "#4c4a4a" : "#e3e3e6")
                                            }
                                            Rectangle {
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: 16
                                                height: 2.5
                                                radius: 1.25
                                                color: Theme.dark ? "#5c5a5a" : "#cfcfd2"
                                            }
                                        }
                                    }
                                }

                                // List view miniature: alternating zebra rows
                                Column {
                                    visible: tabCardWrap.viewKind === "list"
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 4
                                    Repeater {
                                        model: 6
                                        Rectangle {
                                            required property int index
                                            width: parent.width
                                            height: 10
                                            radius: 2.5
                                            color: (index % 2 === 1) ? (Theme.dark ? "#2e2d2d" : "#f4f5f5") : "transparent"
                                            Rectangle {
                                                anchors.left: parent.left; anchors.leftMargin: 5
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 7; height: 6; radius: 1.5
                                                color: index < 2 ? "#4da3f5" : (Theme.dark ? "#5f5d5d" : "#c8c8cc")
                                            }
                                            Rectangle {
                                                anchors.left: parent.left; anchors.leftMargin: 18
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 58 + (index % 3) * 14; height: 3; radius: 1.5
                                                color: Theme.dark ? "#6b6969" : "#c4c4c8"
                                            }
                                            Rectangle {
                                                anchors.right: parent.right; anchors.rightMargin: 6
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 24; height: 3; radius: 1.5
                                                color: Theme.dark ? "#4a4949" : "#dcdce0"
                                            }
                                        }
                                    }
                                }

                                // Column view miniature: 3 Miller columns
                                Row {
                                    visible: tabCardWrap.viewKind === "column"
                                    anchors.fill: parent
                                    Repeater {
                                        model: 3
                                        Item {
                                            required property int index
                                            width: parent.width / 3
                                            height: parent.height
                                            Column {
                                                anchors.left: parent.left; anchors.right: parent.right
                                                anchors.leftMargin: 6; anchors.rightMargin: 6
                                                y: 8; spacing: 6
                                                Repeater {
                                                    model: index === 2 ? 3 : 5
                                                    Rectangle {
                                                        required property int index
                                                        width: parent.width
                                                        height: 7
                                                        radius: 2
                                                        color: (index === 1) ? (Theme.dark ? "#3a3939" : "#e5e5e7") : (Theme.dark ? "#2d2c2c" : "#f3f3f5")
                                                    }
                                                }
                                            }
                                            Rectangle {
                                                visible: index < 2
                                                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
                                                width: 1; color: overview.barRule
                                            }
                                        }
                                    }
                                }

                                // Gallery view miniature: hero preview + bottom filmstrip
                                Item {
                                    visible: tabCardWrap.viewKind === "gallery"
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 2
                                        width: 82; height: 52; radius: 5
                                        color: Theme.dark ? "#353434" : "#ececef"
                                        border.width: 1
                                        border.color: overview.barRule
                                    }
                                    Row {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        spacing: 5
                                        Repeater {
                                            model: 5
                                            Rectangle {
                                                required property int index
                                                width: 18; height: 14; radius: 2.5
                                                color: index === 2 ? overview.accentRing : (Theme.dark ? "#3e3d3d" : "#dedee2")
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Card footer: path + view mode badge
                        Rectangle {
                            id: cardFoot
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 24
                            bottomLeftRadius: 12
                            bottomRightRadius: 12
                            color: overview.cardHeadBg

                            Rectangle {
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.right: parent.right
                                height: 1
                                color: overview.barRule
                            }

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.right: parent.right
                                anchors.rightMargin: 56
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                textFormat: Text.PlainText
                                text: overview.shortPath(tabCardWrap.modelData.url)
                                elide: Text.ElideMiddle
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                color: overview.inkSecondary
                            }

                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: overview.viewLabel(tabCardWrap.viewKind)
                                font.family: Theme.uiFont
                                font.pixelSize: 10
                                color: overview.inkSecondary
                            }
                        }

                        // Top-most crisp rounded card rim / active accent ring
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: tabCardWrap.isActive ? 2 : 1
                            border.color: tabCardWrap.isActive ? overview.accentRing : overview.cardRim
                            z: 5
                        }

                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: overview.highlightedIndex = tabCardWrap.index
                            onClicked: {
                                overview.open = false;
                                overview.tabChosen(tabCardWrap.index);
                            }
                        }
                    }
                }
            }

            // "+ New Tab" card at the end of the grid
            Item {
                width: 224
                height: 156

                Canvas {
                    id: newTabDashed
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.fillStyle = Theme.dark ? "#272525" : "#fafafa";
                        ctx.beginPath();
                        ctx.roundedRect(1, 1, width - 2, height - 2, 12, 12);
                        ctx.fill();
                        ctx.strokeStyle = newTabCardMa.containsMouse
                            ? (Theme.dark ? "#767474" : "#9c9c9c")
                            : (Theme.dark ? "#4b4949" : "#cfcfcf");
                        ctx.lineWidth = 1.25;
                        ctx.setLineDash([5, 4]);
                        ctx.beginPath();
                        ctx.roundedRect(1, 1, width - 2, height - 2, 12, 12);
                        ctx.stroke();
                    }
                    Connections {
                        target: Theme
                        function onDarkChanged() { newTabDashed.requestPaint(); }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "+"
                        font.family: Theme.uiFont
                        font.pixelSize: 28
                        font.weight: Font.Light
                        color: overview.inkSecondary
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: qsTr("New Tab")
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: overview.inkSecondary
                    }
                }

                MouseArea {
                    id: newTabCardMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onContainsMouseChanged: newTabDashed.requestPaint()
                    onClicked: {
                        overview.open = false;
                        overview.newTabRequested();
                    }
                }
            }
        }
    }
}

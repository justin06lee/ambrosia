import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor

// Floating CPU History window (Window ▸ CPU History, ⌘3): a live responsive
// grid of macOS 27.3 per-core rolling history tiles (CpuHistoryTile).
Window {
    id: win

    required property var monitor
    readonly property var histories: monitor.stats.coreHistory.length > 0 ? monitor.stats.coreHistory : [[]]
    readonly property int cols: histories.length <= 2 ? 1 : (histories.length <= 16 ? 2 : 4)
    readonly property int rows: Math.max(1, Math.ceil(histories.length / cols))
    readonly property int utilBar: 24

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    property bool keepOnTop: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0

    function toggleZoom() {
        if (visibility === Window.Maximized)
            showNormal();
        else
            showMaximized();
    }

    width: Math.max(260, cols * 200 + 8)
    height: Math.max(140, utilBar + rows * 84 + 8)
    minimumWidth: 220
    minimumHeight: utilBar + 64
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (keepOnTop ? Qt.WindowStaysOnTopHint : 0)
    title: qsTr("CPU History")

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: qsTr("File")
            Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: qsTr("Window")
            Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
            Platform.MenuItem { text: qsTr("Keep CPU History on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Activity Monitor"); shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: qsTr("CPU Usage"); shortcut: "Ctrl+2"; onTriggered: win.monitor.cpuUsageRequested() }
            Platform.MenuItem { text: qsTr("CPU History"); shortcut: "Ctrl+3"; checkable: true; checked: true; onTriggered: App.activate(win) }
            Platform.MenuItem { text: qsTr("GPU History"); shortcut: "Ctrl+4"; onTriggered: win.monitor.gpuHistoryRequested() }
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: App.activate(win.monitor) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.monitor.cpuUsageRequested() }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.monitor.gpuHistoryRequested() }

    Component.onCompleted: visible = true
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.inspectorRadius);
            Qt.callLater(() => App.shown(win, true));
        }
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: 12
        color: Look.dark ? "#32302d" : "#eeeceb"
        border.width: 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#43413f" : "#d8d8d7")
        clip: true

        // Utility title bar (24pt, draggable) matching macOS 27.3 CPU History panel
        Rectangle {
            width: parent.width
            height: win.utilBar
            topLeftRadius: 12
            topRightRadius: 12
            color: Look.dark ? "#312e2d" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onDoubleTapped: App.titleBarDoubleClick(win)
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 8
                spacing: 7
                HoverHandler { id: lightHover }
                Repeater {
                    model: [
                        { label: qsTr("Close"), rimL: "#de463c", rimD: "#d4554c", topL: "#ff736a", midL: "#fb746e", botL: "#f78b84", topD: "#fa6a5f", midD: "#f55a50", botD: "#ef6b63", act: () => win.close() },
                        { label: qsTr("Minimize"), rimL: "#d99616", rimD: "#d39118", topL: "#ffd34d", midL: "#fec331", botL: "#fbd05c", topD: "#ffd252", midD: "#febe2e", botD: "#f6c64d", act: () => win.showMinimized() },
                        { label: qsTr("Zoom"), rimL: "#25ad36", rimD: "#22a732", topL: "#61d84e", midL: "#55cc41", botL: "#71d243", topD: "#38cf4d", midD: "#27c100", botD: "#2ec92e", act: () => win.toggleZoom() },
                    ]
                    Rectangle {
                        id: uLight
                        required property var modelData
                        readonly property bool lit: win.looksActive || lightHover.hovered
                        width: 10
                        height: 10
                        radius: 5
                        color: lit ? (Look.dark ? modelData.rimD : modelData.rimL) : (Look.dark ? "#585656" : "#efeff3")
                        border.width: lit ? 0 : 0.5
                        border.color: Look.dark ? "#9a9999" : "#d0d0d5"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: uLight.lit ? (Look.dark ? uLight.modelData.topD : uLight.modelData.topL) : (Look.dark ? "#5e5b5a" : "#f5f5f9") }
                                GradientStop { position: 0.55; color: uLight.lit ? (Look.dark ? uLight.modelData.midD : uLight.modelData.midL) : (Look.dark ? "#585656" : "#efeff3") }
                                GradientStop { position: 1.0; color: uLight.lit ? (Look.dark ? uLight.modelData.botD : uLight.modelData.botL) : (Look.dark ? "#545352" : "#f1f2f5") }
                            }
                        }
                        TapHandler { onTapped: uLight.modelData.act() }
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("CPU History")
                font.pixelSize: 11
                font.weight: 500
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: ({ "opsz": 11 })
                color: win.looksActive ? (Look.dark ? "#d8d8d8" : "#4c4c4c") : (Look.dark ? "#6f6d6c" : "#bfbfbf")
            }

            Rectangle {
                y: parent.height
                width: parent.width
                height: 0.5
                color: Look.dark ? "#43413f" : "#d8d8d7"
            }
        }

        // Per-core history grid filling the body (4 pt outer & inner gutters)
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.right: parent.right
            anchors.rightMargin: 4
            y: win.utilBar + 4
            height: parent.height - win.utilBar - 8

            Grid {
                anchors.fill: parent
                columns: win.cols
                spacing: 4

                Repeater {
                    model: win.histories
                    CpuHistoryTile {
                        required property int index
                        required property var modelData
                        width: Math.max(40, (parent.width - (win.cols - 1) * 4) / win.cols)
                        height: Math.max(32, (parent.height - (win.rows - 1) * 4) / win.rows)
                        dark: Look.dark
                        coreLabel: (win.monitor.stats.coreNames && win.monitor.stats.coreNames[index])
                            ? win.monitor.stats.coreNames[index]
                            : qsTr("Core %1").arg(index + 1)
                        samples: modelData
                    }
                }
            }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: ctxMenu.open()
            }
        }

        // Edge resize handles
        Repeater {
            model: [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }

    Platform.Menu {
        id: ctxMenu
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem { text: qsTr("Keep CPU History on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("CPU Usage"); onTriggered: win.monitor.cpuUsageRequested() }
        Platform.MenuItem { text: qsTr("GPU History"); onTriggered: win.monitor.gpuHistoryRequested() }
        Platform.MenuItem { text: qsTr("Activity Monitor"); onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); onTriggered: win.close() }
    }
}

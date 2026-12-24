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
    readonly property int cols: histories.length <= 2 ? 1 : (histories.length <= 8 ? 2 : 4)
    readonly property int rows: Math.max(1, Math.ceil(histories.length / cols))

    property int menusOpen: 0
    property bool shellOpen: false
    property bool keepOnTop: false
    readonly property bool looksActive: active || menusOpen > 0 || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0

    function toggleZoom() {
        if (visibility === Window.Maximized)
            showNormal();
        else
            showMaximized();
    }

    width: Math.max(260, cols * 204 + 16)
    height: Math.max(140, Look.titleBar + rows * 44 + 16)
    minimumWidth: 220
    minimumHeight: Look.titleBar + 64
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (keepOnTop ? Qt.WindowStaysOnTopHint : 0)
    title: "CPU History"

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: "File"
            Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: "Window"
            Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
            Platform.MenuItem { text: "Keep CPU History on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Activity Monitor"; shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: "CPU Usage"; shortcut: "Ctrl+2"; onTriggered: win.monitor.cpuUsageRequested() }
            Platform.MenuItem { text: "CPU History"; shortcut: "Ctrl+3"; checkable: true; checked: true; onTriggered: App.activate(win) }
            Platform.MenuItem { text: "GPU History"; shortcut: "Ctrl+4"; onTriggered: win.monitor.gpuHistoryRequested() }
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
        anchors.fill: parent
        radius: Look.inspectorRadius
        color: "#1a1a1a"
        border.width: 1
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : Look.rim

        // Title bar (32pt, draggable)
        Rectangle {
            width: parent.width
            height: Look.titleBar
            topLeftRadius: Look.inspectorRadius
            topRightRadius: Look.inspectorRadius
            color: Look.inspectorBar

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onDoubleTapped: App.titleBarDoubleClick(win)
            }

            TrafficLights {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                window: win
                zoomable: true
            }

            Label {
                anchors.centerIn: parent
                text: "CPU History"
                font.pixelSize: 13
                font.weight: 600
                color: win.looksActive ? Look.title : Look.titleInactive
            }

            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Look.inspectorBarRule
            }
        }

        // Per-core history grid filling the body
        Item {
            x: 8
            y: Look.titleBar + 8
            width: parent.width - 16
            height: parent.height - Look.titleBar - 16

            Grid {
                anchors.fill: parent
                columns: win.cols
                spacing: 2

                Repeater {
                    model: win.histories
                    CpuHistoryTile {
                        required property int index
                        required property var modelData
                        width: Math.max(40, (parent.width - (win.cols - 1) * 2) / win.cols)
                        height: Math.max(32, (parent.height - (win.rows - 1) * 2) / win.rows)
                        dark: Look.dark
                        coreLabel: "Core " + (index + 1)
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
        Platform.MenuItem { text: "Keep CPU History on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "CPU Usage"; onTriggered: win.monitor.cpuUsageRequested() }
        Platform.MenuItem { text: "GPU History"; onTriggered: win.monitor.gpuHistoryRequested() }
        Platform.MenuItem { text: "Activity Monitor"; onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; onTriggered: win.close() }
    }
}

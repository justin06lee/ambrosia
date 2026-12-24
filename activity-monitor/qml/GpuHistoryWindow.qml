import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor

// Floating GPU History window (Window ▸ GPU History, ⌘4): live per-GPU
// utilization history graphs backed by Linux DRM sysfs & fdinfo counters.
Window {
    id: win

    required property var monitor
    readonly property var histories: monitor.stats.gpuHistory.length > 0 ? monitor.stats.gpuHistory : [[]]
    readonly property var names: monitor.stats.gpuNames.length > 0 ? monitor.stats.gpuNames : ["GPU 1"]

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

    width: 340
    height: Math.max(124, Look.titleBar + histories.length * 72 + 16)
    minimumWidth: 240
    minimumHeight: Look.titleBar + 72
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (keepOnTop ? Qt.WindowStaysOnTopHint : 0)
    title: "GPU History"

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: "File"
            Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: "Window"
            Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
            Platform.MenuItem { text: "Keep GPU History on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Activity Monitor"; shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: "CPU Usage"; shortcut: "Ctrl+2"; onTriggered: win.monitor.cpuUsageRequested() }
            Platform.MenuItem { text: "CPU History"; shortcut: "Ctrl+3"; onTriggered: win.monitor.cpuHistoryRequested() }
            Platform.MenuItem { text: "GPU History"; shortcut: "Ctrl+4"; checkable: true; checked: true; onTriggered: App.activate(win) }
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: App.activate(win.monitor) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.monitor.cpuUsageRequested() }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.monitor.cpuHistoryRequested() }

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
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            TrafficLights {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                window: win
                zoomable: true
            }
            Label {
                anchors.centerIn: parent
                text: "GPU History"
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

        Column {
            x: 8
            y: Look.titleBar + 8
            width: parent.width - 16
            height: parent.height - Look.titleBar - 16
            spacing: 4

            Repeater {
                model: win.histories
                CpuHistoryTile {
                    required property int index
                    required property var modelData
                    width: parent.width
                    height: Math.max(44, (parent.height - Math.max(0, win.histories.length - 1) * 4) / Math.max(1, win.histories.length))
                    dark: Look.dark
                    coreLabel: win.names[index] ?? ("GPU " + (index + 1))
                    samples: modelData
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
        Platform.MenuItem { text: "Keep GPU History on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "CPU Usage"; onTriggered: win.monitor.cpuUsageRequested() }
        Platform.MenuItem { text: "CPU History"; onTriggered: win.monitor.cpuHistoryRequested() }
        Platform.MenuItem { text: "Activity Monitor"; onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; onTriggered: win.close() }
    }
}

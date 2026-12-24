import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor

// Floating CPU Usage window (Window ▸ CPU Usage, ⌘2): one live macOS 27.3
// 20-segment vertical LED meter (CpuCoreMeter) per logical processor core.
Window {
    id: win

    required property var monitor
    readonly property var cores: monitor.stats.coreUsage.length > 0 ? monitor.stats.coreUsage : [{ user: 0, system: 0, total: 0 }]
    readonly property int perRow: cores.length > 16 ? Math.ceil(cores.length / 2) : cores.length
    readonly property int rowCount: Math.max(1, Math.ceil(cores.length / Math.max(1, perRow)))
    readonly property int pad: 10
    readonly property int gap: 6
    readonly property int contentW: Math.max(172, pad * 2 + perRow * 30 + Math.max(0, perRow - 1) * gap)
    readonly property int contentH: Look.titleBar + pad * 2 + rowCount * 89 + Math.max(0, rowCount - 1) * gap

    property int menusOpen: 0
    property bool shellOpen: false
    property bool keepOnTop: false
    readonly property bool looksActive: active || menusOpen > 0 || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0

    function toggleZoom() {}

    width: contentW
    height: contentH
    minimumWidth: contentW
    maximumWidth: contentW
    minimumHeight: contentH
    maximumHeight: contentH
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (keepOnTop ? Qt.WindowStaysOnTopHint : 0)
    title: "CPU Usage"

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: "File"
            Platform.MenuItem { text: "Close"; shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: "Window"
            Platform.MenuItem { text: "Minimize"; shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
            Platform.MenuItem { text: "Keep CPU Usage on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: "Activity Monitor"; shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: "CPU Usage"; shortcut: "Ctrl+2"; checkable: true; checked: true; onTriggered: App.activate(win) }
            Platform.MenuItem { text: "CPU History"; shortcut: "Ctrl+3"; onTriggered: win.monitor.cpuHistoryRequested() }
            Platform.MenuItem { text: "GPU History"; shortcut: "Ctrl+4"; onTriggered: win.monitor.gpuHistoryRequested() }
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; onActivated: App.activate(win.monitor) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.monitor.cpuHistoryRequested() }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.monitor.gpuHistoryRequested() }

    Component.onCompleted: visible = true
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.inspectorRadius);
            Qt.callLater(() => App.shown(win, true));
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Look.inspectorRadius
        color: Look.dark ? "#313030" : "#eeeceb"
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
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            TrafficLights {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                window: win
                zoomable: false
            }

            Label {
                anchors.centerIn: parent
                text: "CPU Usage"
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

        Grid {
            x: Math.round((parent.width - width) / 2)
            y: Look.titleBar + win.pad
            columns: win.perRow
            spacing: win.gap

            Repeater {
                model: win.cores
                CpuCoreMeter {
                    required property var modelData
                    dark: Look.dark
                    usage: modelData.total ?? 0
                    systemUsage: modelData.system ?? 0
                }
            }
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: ctxMenu.open()
        }
    }

    Platform.Menu {
        id: ctxMenu
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem { text: "Keep CPU Usage on Top"; checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "CPU History"; onTriggered: win.monitor.cpuHistoryRequested() }
        Platform.MenuItem { text: "GPU History"; onTriggered: win.monitor.gpuHistoryRequested() }
        Platform.MenuItem { text: "Activity Monitor"; onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: "Close"; onTriggered: win.close() }
    }
}

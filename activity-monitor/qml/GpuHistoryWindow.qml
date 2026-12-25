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
    readonly property int utilBar: 24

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
    height: Math.max(124, utilBar + histories.length * 72 + 8)
    minimumWidth: 240
    minimumHeight: utilBar + 72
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
        radius: 12
        color: Look.dark ? "#32302d" : "#eeeceb"
        border.width: 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#43413f" : "#d8d8d7")
        clip: true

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
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            Row {
                x: 8
                y: 7
                spacing: 7
                HoverHandler { id: lightHover }
                Repeater {
                    model: [
                        { label: "Close", rimL: "#de463c", rimD: "#d4554c", topL: "#ff736a", midL: "#fb746e", botL: "#f78b84", topD: "#fa6a5f", midD: "#f55a50", botD: "#ef6b63", act: () => win.close() },
                        { label: "Minimize", rimL: "#d99616", rimD: "#d39118", topL: "#ffd34d", midL: "#fec331", botL: "#fbd05c", topD: "#ffd252", midD: "#febe2e", botD: "#f6c64d", act: () => win.showMinimized() },
                        { label: "Zoom", rimL: "#25ad36", rimD: "#22a732", topL: "#61d84e", midL: "#55cc41", botL: "#71d243", topD: "#38cf4d", midD: "#27c100", botD: "#2ec92e", act: () => win.toggleZoom() },
                    ]
                    Rectangle {
                        id: uLight
                        required property var modelData
                        readonly property bool lit: win.looksActive || lightHover.hovered
                        width: 10
                        height: 10
                        radius: 5
                        color: lit ? (Look.dark ? modelData.rimD : modelData.rimL) : (Look.dark ? "#575655" : "#f0f0f2")
                        border.width: lit ? 0 : (Look.dark ? 0.5 : 0.75)
                        border.color: Look.dark ? "#6b6a69" : "#d4d3d7"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: uLight.lit ? (Look.dark ? uLight.modelData.topD : uLight.modelData.topL) : (Look.dark ? "#5c5b5a" : "#f5f5f7") }
                                GradientStop { position: 0.55; color: uLight.lit ? (Look.dark ? uLight.modelData.midD : uLight.modelData.midL) : (Look.dark ? "#555453" : "#efeff1") }
                                GradientStop { position: 1.0; color: uLight.lit ? (Look.dark ? uLight.modelData.botD : uLight.modelData.botL) : (Look.dark ? "#525150" : "#ebecef") }
                            }
                        }
                        TapHandler { onTapped: uLight.modelData.act() }
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                text: "GPU History"
                font.pixelSize: 11
                font.weight: 400
                font.variableAxes: ({ "opsz": 11 })
                color: win.looksActive ? (Look.dark ? "#d8d8d8" : "#4c4c4c") : (Look.dark ? "#757473" : "#b2b2b2")
            }
            Rectangle {
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: Look.dark ? "#43413f" : "#d8d8d7"
            }
        }

        Column {
            x: 4
            y: win.utilBar + 4
            width: parent.width - 8
            height: parent.height - win.utilBar - 8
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

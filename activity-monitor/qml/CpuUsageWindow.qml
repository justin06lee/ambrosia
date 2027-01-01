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
    readonly property int utilBar: 24
    readonly property int pad: 8
    readonly property int gap: 8
    readonly property int contentW: Math.max(172, pad * 2 + perRow * 30 + Math.max(0, perRow - 1) * gap)
    readonly property int contentH: utilBar + 17 + rowCount * 89 + Math.max(0, rowCount - 1) * gap

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    property bool keepOnTop: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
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
    title: qsTr("CPU Usage")

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: qsTr("File")
            Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: qsTr("Window")
            Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
            Platform.MenuItem { text: qsTr("Keep CPU Usage on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Activity Monitor"); shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: qsTr("CPU Usage"); shortcut: "Ctrl+2"; checkable: true; checked: true; onTriggered: App.activate(win) }
            Platform.MenuItem { text: qsTr("CPU History"); shortcut: "Ctrl+3"; onTriggered: win.monitor.cpuHistoryRequested() }
            Platform.MenuItem { text: qsTr("GPU History"); shortcut: "Ctrl+4"; onTriggered: win.monitor.gpuHistoryRequested() }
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
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: 12
        color: Look.dark ? "#313030" : "#eeeceb"
        border.width: 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Look.dark ? "#9a9a9a" : "#444444") : (Look.dark ? "#424141" : "#d8d8d7")
        clip: true

        // Blank 24pt utility title bar matching macOS 27.3 CPU Usage floating window
        Rectangle {
            width: parent.width
            height: win.utilBar
            topLeftRadius: 12
            topRightRadius: 12
            color: Look.dark ? "#313030" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 8
                spacing: 7
                HoverHandler { id: lightHover }
                Repeater {
                    model: [
                        { label: qsTr("Close"), on: true, rimL: "#de463c", rimD: "#d4554c", topL: "#ff736a", midL: "#fb746e", botL: "#f78b84", topD: "#fa6a5f", midD: "#f55a50", botD: "#ef6b63", act: () => win.close() },
                        { label: qsTr("Minimize"), on: true, rimL: "#d99616", rimD: "#d39118", topL: "#ffd34d", midL: "#fec331", botL: "#fbd05c", topD: "#ffd252", midD: "#febe2e", botD: "#f6c64d", act: () => win.showMinimized() },
                        { label: qsTr("Zoom"), on: false, rimL: "#25ad36", rimD: "#22a732", topL: "#61d84e", midL: "#55cc41", botL: "#71d243", topD: "#38cf4d", midD: "#27c100", botD: "#2ec92e", act: () => {} },
                    ]
                    Rectangle {
                        id: uLight
                        required property var modelData
                        readonly property bool lit: modelData.on && (win.looksActive || lightHover.hovered)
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
                                GradientStop { position: 0.0; color: uLight.lit ? (Look.dark ? uLight.modelData.topD : uLight.modelData.topL) : (Look.dark ? "#5c5b5a" : "#f5f5f7") }
                                GradientStop { position: 0.55; color: uLight.lit ? (Look.dark ? uLight.modelData.midD : uLight.modelData.midL) : (Look.dark ? "#555453" : "#efeff1") }
                                GradientStop { position: 1.0; color: uLight.lit ? (Look.dark ? uLight.modelData.botD : uLight.modelData.botL) : (Look.dark ? "#525150" : "#ebecef") }
                            }
                        }
                        TapHandler { enabled: uLight.modelData.on; onTapped: uLight.modelData.act() }
                    }
                }
            }

            Rectangle {
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: Look.dark ? "#424141" : "#d8d8d7"
            }
        }

        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.utilBar + 8.5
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
        Platform.MenuItem { text: qsTr("Keep CPU Usage on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("CPU History"); onTriggered: win.monitor.cpuHistoryRequested() }
        Platform.MenuItem { text: qsTr("GPU History"); onTriggered: win.monitor.gpuHistoryRequested() }
        Platform.MenuItem { text: qsTr("Activity Monitor"); onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); onTriggered: win.close() }
    }
}

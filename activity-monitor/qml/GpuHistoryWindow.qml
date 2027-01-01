import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor

// Floating GPU History utility panel (Window ▸ GPU History, ⌘4), pixel-matched
// to macOS 27.3 Golden Gate Activity Monitor (300×274 pt: 24 pt utility bar
// with disabled Minimize light, #d7d7d7/#888787 6 pt bezel, #000000 live canvas).
Window {
    id: win

    required property var monitor
    readonly property var histories: monitor.stats.gpuHistory.length > 0 ? monitor.stats.gpuHistory : [[]]
    readonly property var names: monitor.stats.gpuNames.length > 0 ? monitor.stats.gpuNames : [qsTr("GPU %1").arg(1)]
    readonly property int utilBar: 24

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    property bool keepOnTop: false
    property bool forceActive: false
    readonly property bool looksActive: active || forceActive || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0

    function toggleZoom() {
        if (visibility === Window.Maximized)
            showNormal();
        else
            showMaximized();
    }

    width: 300
    height: Math.max(274, utilBar + histories.length * 244 + 6)
    minimumWidth: 240
    minimumHeight: utilBar + 120
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint | (keepOnTop ? Qt.WindowStaysOnTopHint : 0)
    title: qsTr("GPU History")

    readonly property Appearance appearance: Appearance {}

    Platform.MenuBar {
        Platform.Menu {
            title: qsTr("File")
            Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: qsTr("Window")
            Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; enabled: false }
            Platform.MenuItem { text: qsTr("Keep GPU History on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Activity Monitor"); shortcut: "Ctrl+1"; onTriggered: App.activate(win.monitor) }
            Platform.MenuItem { text: qsTr("CPU Usage"); shortcut: "Ctrl+2"; onTriggered: win.monitor.cpuUsageRequested() }
            Platform.MenuItem { text: qsTr("CPU History"); shortcut: "Ctrl+3"; onTriggered: win.monitor.cpuHistoryRequested() }
            Platform.MenuItem { text: qsTr("GPU History"); shortcut: "Ctrl+4"; checkable: true; checked: true; onTriggered: App.activate(win) }
        }
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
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
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: 10
        color: Look.dark ? "#888787" : "#d7d7d7"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Look.dark ? "#c8c8c8" : "#444444")
            : (Look.dark ? "#545353" : "#c8c8c8")
        clip: true

        // 24 pt macOS 27.3 utility title bar
        Rectangle {
            width: parent.width
            height: win.utilBar
            topLeftRadius: 10
            topRightRadius: 10
            color: Look.dark ? "#2a2828" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 8
                y: 7
                spacing: 6.5
                HoverHandler { id: lightHover }
                Repeater {
                    model: [
                        { label: qsTr("Close"), enabled: true, rimL: "#de463c", rimD: "#d4554c", topL: "#ff736a", midL: "#fb746e", botL: "#f78b84", topD: "#fa6a5f", midD: "#f55a50", botD: "#ef6b63", act: () => win.close() },
                        { label: qsTr("Minimize"), enabled: false, rimL: "#c8c8c8", rimD: "#7b7a79", topL: "#f2f2f2", midL: "#ebebeb", botL: "#e8e8e8", topD: "#5c5b5a", midD: "#555453", botD: "#525150", act: () => {} },
                        { label: qsTr("Zoom"), enabled: true, rimL: "#25ad36", rimD: "#22a732", topL: "#61d84e", midL: "#55cc41", botL: "#71d243", topD: "#38cf4d", midD: "#27c100", botD: "#2ec92e", act: () => win.toggleZoom() },
                    ]
                    Rectangle {
                        id: uLight
                        required property var modelData
                        readonly property bool lit: modelData.enabled && (win.looksActive || lightHover.hovered)
                        width: 10.5
                        height: 10.5
                        radius: 5.25
                        color: lit ? (Look.dark ? modelData.rimD : modelData.rimL) : (Look.dark ? "#575655" : "#ebebeb")
                        border.width: lit ? 0 : 0.75
                        border.color: Look.dark ? "#767574" : "#c8c8c8"
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 0.75
                            radius: width / 2
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: uLight.lit ? (Look.dark ? uLight.modelData.topD : uLight.modelData.topL) : (Look.dark ? "#5c5b5a" : "#f5f5f5") }
                                GradientStop { position: 0.55; color: uLight.lit ? (Look.dark ? uLight.modelData.midD : uLight.modelData.midL) : (Look.dark ? "#555453" : "#ededed") }
                                GradientStop { position: 1.0; color: uLight.lit ? (Look.dark ? uLight.modelData.botD : uLight.modelData.botL) : (Look.dark ? "#525150" : "#e8e8e8") }
                            }
                        }
                        TapHandler {
                            enabled: uLight.modelData.enabled
                            onTapped: uLight.modelData.act()
                        }
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                text: qsTr("GPU History")
                textFormat: Text.PlainText
                font.pixelSize: 12
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(12, text)
                font.variableAxes: Theme.axesFor(12, Look.dark)
                color: win.looksActive ? (Look.dark ? "#b4b3b3" : "#4d4d4d") : (Look.dark ? "#757473" : "#a8a8a8")
            }
        }

        Rectangle {
            y: win.utilBar
            width: parent.width
            height: 0.5
            color: Look.dark ? "#929191" : "#c4c4c4"
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: win.utilBar + 6
            height: parent.height - win.utilBar - 12
            spacing: 6

            Repeater {
                model: win.histories
                Rectangle {
                    id: gpuTile
                    required property int index
                    required property var modelData
                    readonly property string gpuLabel: win.names[index] ?? qsTr("GPU %1").arg(index + 1)

                    width: parent.width
                    height: Math.max(80, (parent.height - Math.max(0, win.histories.length - 1) * 6) / Math.max(1, win.histories.length))
                    color: "#000000"

                    Canvas {
                        id: graphCanvas
                        LayoutMirroring.enabled: false
                        anchors.fill: parent
                        anchors.margins: 2
                        visible: gpuTile.modelData && gpuTile.modelData.length > 0
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            const arr = gpuTile.modelData || [];
                            const n = arr.length;
                            if (n <= 0) return;
                            const colW = 3;
                            const colStep = 4;
                            const maxCols = Math.max(1, Math.floor(width / colStep));
                            const count = Math.min(n, maxCols);
                            const startIdx = n - count;
                            const segH = 2;
                            const segStep = 3;
                            const maxSegs = Math.max(1, Math.floor(height / segStep));
                            ctx.fillStyle = "#0a84ff";
                            for (let k = 0; k < count; ++k) {
                                const s = arr[startIdx + k];
                                const u = Math.max(0, Math.min(1, s ? (s.user || 0) : 0));
                                const x = width - (count - k) * colStep + 1;
                                const segs = Math.round(u * maxSegs);
                                for (let r = 0; r < segs && r < maxSegs; ++r)
                                    ctx.fillRect(x, height - (r + 1) * segStep + 1, colW, segH);
                            }
                        }
                        Connections {
                            target: gpuTile
                            function onModelDataChanged() { graphCanvas.requestPaint(); }
                        }
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        y: 5.5
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: gpuTile.gpuLabel
                        textFormat: Text.PlainText
                        color: "#ffffff"
                        font.family: Theme.uiFont
                        font.pixelSize: 14
                        font.weight: 400
                        font.letterSpacing: Theme.trackingFor(14, text)
                        font.variableAxes: Theme.axesFor(14, true)
                        renderType: Text.NativeRendering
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
        Platform.MenuItem { text: qsTr("Keep GPU History on Top"); checkable: true; checked: win.keepOnTop; onTriggered: win.keepOnTop = !win.keepOnTop }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("CPU Usage"); onTriggered: win.monitor.cpuUsageRequested() }
        Platform.MenuItem { text: qsTr("CPU History"); onTriggered: win.monitor.cpuHistoryRequested() }
        Platform.MenuItem { text: qsTr("Activity Monitor"); onTriggered: App.activate(win.monitor) }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Close"); onTriggered: win.close() }
    }
}

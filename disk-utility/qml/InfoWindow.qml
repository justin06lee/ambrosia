import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import DiskUtility

// A disk's or volume's Info window, 480 by 302 as macOS 27's (Look.qml):
// its name on a bar 32 tall, and under it what is known of it in rows 19
// apart, every other one on a band (disks.mjs info()). It follows the
// thing: a volume mounted while it is open says so.
Window {
    id: win

    // The key of what it is about, its name, and its rows [name, value].
    property string key
    property string name
    property var rows: []

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property int corner: Look.infoRadius
    onActiveChanged: if (active) menusOpen = 0

    function takeKeys() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {
        visibility === Window.Maximized ? showNormal() : showMaximized();
    }

    width: Look.infoWidth
    height: Look.infoHeight
    minimumWidth: 320
    minimumHeight: 140
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: qsTr("%1 Info").arg(name)

    readonly property Appearance appearance: Appearance {}
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.infoRadius);
            if (App.sheet === "info")
                Qt.callLater(App.shown, win);
        }
    }
    Component.onCompleted: {
        takeKeys();
        if (visible && App.sheet === "info")
            Qt.callLater(App.shown, win);
    }

    function localizeValue(text) {
        if (!text) return "";
        const s = String(text);
        if (s === "Zero KB") return qsTr("Zero KB");
        if (s === "1 byte") return qsTr("1 byte");
        const bm = /^(\d+) bytes$/.exec(s);
        if (bm) return qsTr("%1 bytes").arg(bm[1]);
        if (s === "Logical Volume" || s === "Disk Image" || s === "Disk Image Volume")
            return qsTr(s);
        const m = s.match(/^(.+?)\s+(Internal|External)\s+Physical\s+(Disk|Volume)$/);
        if (m) {
            const bus = qsTr(m[1]);
            if (m[2] === "Internal" && m[3] === "Disk") return qsTr("%1 Internal Physical Disk").arg(bus);
            if (m[2] === "Internal" && m[3] === "Volume") return qsTr("%1 Internal Physical Volume").arg(bus);
            if (m[2] === "External" && m[3] === "Disk") return qsTr("%1 External Physical Disk").arg(bus);
            return qsTr("%1 External Physical Volume").arg(bus);
        }
        return qsTr(s);
    }

    function formattedInfo() {
        return win.rows.map(r => qsTr(String(r[0] ?? "")) + "\t" + localizeValue(r[1])).join("\n");
    }
    function copyAllInfo() {
        const out = formattedInfo();
        if (out.length > 0)
            App.copyText(out);
    }
    function saveInfoAs() {
        const out = formattedInfo();
        if (out.length > 0)
            App.saveTextFile(qsTr("%1 Info").arg(win.name || qsTr("Disk")) + ".txt", out);
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; onActivated: win.copyAllInfo() }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; onActivated: win.saveInfoAs() }

    Platform.Menu {
        id: rowMenu
        property string rowLabel: ""
        property string rowValue: ""
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Value")
            enabled: rowMenu.rowValue !== ""
            onTriggered: App.copyText(rowMenu.rowValue)
        }
        Platform.MenuItem {
            text: qsTr("Copy Row")
            enabled: rowMenu.rowLabel !== ""
            onTriggered: App.copyText(rowMenu.rowLabel + "\t" + rowMenu.rowValue)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Copy All Info")
            enabled: win.rows.length > 0
            onTriggered: win.copyAllInfo()
        }
        Platform.MenuItem {
            text: qsTr("Save Info As…")
            enabled: win.rows.length > 0
            onTriggered: win.saveInfoAs()
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        radius: win.visibility === Window.Maximized ? 0 : win.corner
        color: Look.infoGround
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Look.dark ? "#9a9a9a" : "#444444"
        clip: true

        Item {
            id: keys
            focus: true
            Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.close(); }
        }

        Flickable {
            id: list
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.rightMargin: 17
            y: Look.titleBar + 0.5
            height: parent.height - y - 17
            contentWidth: Math.max(width, column.maxWidth)
            contentHeight: column.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            property bool userScrolledX: false
            onContentWidthChanged: {
                if (frame.LayoutMirroring.enabled && !userScrolledX)
                    contentX = Math.max(0, contentWidth - width);
            }
            onWidthChanged: {
                if (frame.LayoutMirroring.enabled && !userScrolledX)
                    contentX = Math.max(0, contentWidth - width);
            }
            onDraggingHorizontallyChanged: if (draggingHorizontally) userScrolledX = true

            Column {
                id: column
                property real maxWidth: list.width
                width: Math.max(list.width, maxWidth)
                topPadding: 4.5
                Repeater {
                    model: win.rows
                    Rectangle {
                        required property var modelData
                        required property int index
                        width: column.width
                        height: Look.infoRow
                        color: index % 2 === 1 ? Look.infoBand : "transparent"
                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 18
                            width: 233
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -0.5
                            horizontalAlignment: Text.AlignLeft
                            font.weight: 400
                            elide: Text.ElideRight
                            text: qsTr(modelData[0])
                            color: Look.infoText
                        }
                        Label {
                            id: valLabel
                            anchors.left: parent.left
                            anchors.leftMargin: 258
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: -0.5
                            horizontalAlignment: Text.AlignLeft
                            font.weight: 400
                            text: win.localizeValue(modelData[1])
                            color: Look.infoText
                            onImplicitWidthChanged: {
                                const need = 258 + implicitWidth + 18;
                                if (need > column.maxWidth) column.maxWidth = need;
                            }
                            Component.onCompleted: {
                                const need = 258 + implicitWidth + 18;
                                if (need > column.maxWidth) column.maxWidth = need;
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: {
                                rowMenu.rowLabel = modelData[0];
                                rowMenu.rowValue = modelData[1];
                                rowMenu.open();
                            }
                        }
                    }
                }
            }
        }

        // Right vertical scrollbar pill track & thumb (x=466..477, y=35..282).
        Rectangle {
            id: vTrack
            anchors.right: parent.right
            anchors.rightMargin: 3
            y: Look.titleBar + 3
            width: 11
            height: Math.max(24, list.height - 6)
            radius: 5.5
            color: Look.infoScrollTrack
            readonly property real ratio: Math.min(1, list.height / Math.max(1, list.contentHeight))
            readonly property real thumbH: Math.max(24, Math.round(height * ratio))
            readonly property real maxY: Math.max(0, height - thumbH)
            Rectangle {
                id: vThumb
                width: parent.width
                height: parent.thumbH
                y: list.contentHeight > list.height
                    ? Math.round((list.contentY / (list.contentHeight - list.height)) * parent.maxY) : 0
                radius: 5.5
                color: Look.infoScrollThumb
                MouseArea {
                    anchors.fill: parent
                    property real startY
                    property real startContentY
                    onPressed: (mouse) => { startY = mouse.y; startContentY = list.contentY }
                    onPositionChanged: (mouse) => {
                        if (!pressed || vTrack.maxY <= 0 || list.contentHeight <= list.height) return;
                        const delta = (mouse.y - startY) * (list.contentHeight - list.height) / vTrack.maxY;
                        list.contentY = Math.max(0, Math.min(list.contentHeight - list.height, startContentY + delta));
                    }
                }
            }
        }

        // Bottom horizontal scrollbar pill track & thumb (x=11..460, y=288..299).
        Rectangle {
            id: hTrack
            anchors.left: parent.left
            anchors.leftMargin: 11
            y: frame.height - 14
            width: Math.max(24, list.width - 14)
            height: 11
            radius: 5.5
            color: Look.infoScrollTrack
            readonly property real ratio: Math.min(1, list.width / Math.max(1, list.contentWidth))
            readonly property real thumbW: Math.max(24, Math.round(width * ratio))
            readonly property real maxX: Math.max(0, width - thumbW)
            Rectangle {
                id: hThumb
                height: parent.height
                width: parent.thumbW
                x: list.contentWidth > list.width
                    ? Math.round((list.contentX / (list.contentWidth - list.width)) * parent.maxX) : 0
                radius: 5.5
                color: Look.infoScrollThumb
                MouseArea {
                    anchors.fill: parent
                    property real startX
                    property real startContentX
                    onPressed: (mouse) => { startX = mouse.x; startContentX = list.contentX; list.userScrolledX = true }
                    onPositionChanged: (mouse) => {
                        if (!pressed || hTrack.maxX <= 0 || list.contentWidth <= list.width) return;
                        const delta = (mouse.x - startX) * (list.contentWidth - list.width) / hTrack.maxX;
                        list.contentX = Math.max(0, Math.min(list.contentWidth - list.width, startContentX + delta));
                    }
                }
            }
        }

        // Bottom-right corner well between the two scrollbar tracks.
        Rectangle {
            anchors.right: parent.right
            y: frame.height - 16
            width: 16
            height: 16
            color: Look.infoScrollCorner
        }

        // The title bar: the window moves by it.
        Rectangle {
            width: parent.width
            height: Look.titleBar
            topLeftRadius: frame.radius
            topRightRadius: frame.radius
            color: Look.infoBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
            TrafficLights {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                window: win
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 82
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Item {
                    width: 16
                    height: 16
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -1
                    DiskIcon {
                        anchors.centerIn: parent
                        scale: 0.25
                        kind: "internal"
                    }
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 22
                    elide: Text.ElideRight
                    text: win.title
                    font.weight: 700
                    color: win.looksActive ? Look.infoTitle : Look.titleInactive
                }
            }
            Rectangle {
                y: parent.height
                width: parent.width
                height: 0.5
                color: Look.infoHairline
            }
        }

        // Resizing by the edges and corners.
        Repeater {
            model: [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 4, shape: Qt.SizeVerCursor },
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
}

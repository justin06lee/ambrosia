import QtQuick
import Ambrosia

// Finder iOS/iPadOS Device Sync Options pane (DeviceOptionsIOSViewController.nib, 487×240 pt).
// Measured against macOS 27.3 AMPDevices DeviceOptionsIOSViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 487
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool preferSdVideos: true
    property bool syncOnlyCheckedSongs: true
    property bool showOnWifi: true
    property bool autoSyncWhenConnected: true
    property bool manuallyManageMedia: true
    property bool convertHigherBitRate: true
    property int bitRateIndex: 0
    readonly property var bitRates: ["128 kbps AAC", "192 kbps AAC", "256 kbps AAC"]

    signal configureAccessibilityRequested()
    signal resetWarningsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: -2
        y: 0
        width: 99.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Options:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    component SyncCheckRow: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        x: 107.5
        width: 360
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: parent.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: scChk
                anchors.fill: parent
                visible: parent.parent.checked
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.6, 8.2);
                    ctx.lineTo(6.6, 11.4);
                    ctx.lineTo(12.2, 4.6);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    SyncCheckRow {
        y: 0
        checked: root.preferSdVideos
        label: "Prefer standard definition videos"
        onToggled: root.preferSdVideos = !root.preferSdVideos
    }
    SyncCheckRow {
        y: 24
        checked: root.syncOnlyCheckedSongs
        label: "Sync only checked songs"
        onToggled: root.syncOnlyCheckedSongs = !root.syncOnlyCheckedSongs
    }
    SyncCheckRow {
        y: 48
        checked: root.showOnWifi
        label: "Show this phone when on Wi-Fi"
        onToggled: root.showOnWifi = !root.showOnWifi
    }
    SyncCheckRow {
        y: 72
        checked: root.autoSyncWhenConnected
        label: "Automatically sync when this phone is connected"
        onToggled: root.autoSyncWhenConnected = !root.autoSyncWhenConnected
    }
    SyncCheckRow {
        y: 96
        checked: root.manuallyManageMedia
        label: "Manually manage music, movies, and TV shows"
        onToggled: root.manuallyManageMedia = !root.manuallyManageMedia
    }
    SyncCheckRow {
        y: 120
        checked: root.convertHigherBitRate
        label: "Convert higher bit rate songs to"
        onToggled: root.convertHigherBitRate = !root.convertHigherBitRate
    }

    // Bitrate popup (123.5, 140, 134.5x24)
    Rectangle {
        x: 123.5
        y: 140
        width: 134.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.bitRates[root.bitRateIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: brChev
            x: parent.width - 17
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 12
            property color strokeColor: root.btnText
            onStrokeColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 1.3;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(1.5, 4.5);
                ctx.lineTo(4.0, 2.0);
                ctx.lineTo(6.5, 4.5);
                ctx.moveTo(1.5, 7.5);
                ctx.lineTo(4.0, 10.0);
                ctx.lineTo(6.5, 7.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.bitRateIndex = (root.bitRateIndex + 1) % root.bitRates.length
        }
    }

    Rectangle {
        x: 107.5
        y: 174
        width: 172.5
        height: 24
        radius: 6
        color: accMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Configure Accessibility..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: accMa
            anchors.fill: parent
            onClicked: root.configureAccessibilityRequested()
        }
    }

    Rectangle {
        x: 107.5
        y: 214
        width: 172.5
        height: 24
        radius: 6
        color: rstMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Reset Warnings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: rstMa
            anchors.fill: parent
            onClicked: root.resetWarningsRequested()
        }
    }
}

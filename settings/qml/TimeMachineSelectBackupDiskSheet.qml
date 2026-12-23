// macOS 27.3 Time Machine Select Backup Disk sheet (Finder BackupVolumeBrowserWindow).
// Pixel-matched against macOS 27.3 BackupVolumeBrowserWindow (372×335 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 372
    implicitHeight: 335
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool busy: true
    property int phase: 0

    signal cancelled()
    signal useSelectedDiskRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: tmSpin.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 332
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "These disks contain Time Machine backups. Select the disk you want to use with Time Machine:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // Backup disk list well (x:20 y:73 w:332 h:208)
    Rectangle {
        x: 20
        y: 73
        width: 332
        height: 208
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Bottom-left 8-spoke progress spinner (16x16 at x:20 y:295)
    Canvas {
        id: tmSpin
        visible: root.busy
        x: 20
        y: 295
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkCols = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightCols = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cols = root.dark ? darkCols : lightCols
            ctx.lineWidth = 1.75
            ctx.lineCap = "round"
            var cx = 8, cy = 8
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.0 * Math.cos(a), cy + 4.0 * Math.sin(a))
                ctx.lineTo(cx + 7.0 * Math.cos(a), cy + 7.0 * Math.sin(a))
                ctx.stroke()
            }
        }
    }

    // Cancel button (x:139.5 y:291 w:66 h:24)
    Rectangle {
        x: 139.5
        y: 291
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#434141" : "#dcdcdc") : root.btnFill

        Text { anchors.centerIn: parent; text: "Cancel"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Use Selected Disk button (x:217.5 y:291 w:134.5 h:24)
    Rectangle {
        x: 217.5
        y: 291
        width: 134.5
        height: 24
        radius: 6
        color: useArea.pressed ? (root.dark ? "#434141" : "#dcdcdc") : root.btnFill

        Text { anchors.centerIn: parent; text: "Use Selected Disk"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: useArea; anchors.fill: parent; onClicked: root.useSelectedDiskRequested() }
    }
}

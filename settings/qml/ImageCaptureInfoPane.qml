// ImageCaptureInfoPane.qml — Image Capture device diagnostics log and action bar pane
// Nib: ImageKit.framework/IKICInfoView.nib (480x220)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string deviceTitle: "Label"
    property string infoLog: ""
    property bool loading: true
    property int phase: 0

    signal saveClicked()
    signal refreshClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color logBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color labelText: dark ? "#e3e2e2" : "#212121"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: capSpin.requestPaint()

    Rectangle { x: 0; y: 0; width: 480; height: 48; color: root.windowBg }
    Rectangle { x: 0; y: 48; width: 480; height: 172; color: root.logBg }

    Text {
        x: 20; y: 23; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.deviceTitle
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }

    Canvas {
        id: capSpin
        x: 322; y: 22; width: 16; height: 16
        visible: root.loading
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cx = 8.0, cy = 8.0
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = ((i + root.phase) % 8) * Math.PI / 4 - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { capSpin.requestPaint() } }
    }

    Rectangle {
        x: 346; y: 20; width: 45.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }

    Rectangle {
        x: 399.5; y: 20; width: 60.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Refresh"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.refreshClicked() }
    }
}

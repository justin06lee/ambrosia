// macOS 27.3 Camera Picker inline row (CameraPicker-view-229x27).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 229
    implicitHeight: 27
    width: implicitWidth
    height: implicitHeight
    clip: true
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string labelText: "Camera"
    property string selectedCamera: ""
    property bool pickerEnabled: false
    signal pickerClicked()

    Text {
        x: 0
        y: 5.5
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Popup pill: x=55..112.5 (w=57.5), y=0..24 (h=24), r=6
    Rectangle {
        x: 55
        y: 0
        width: 57.5
        height: 24
        radius: 6
        color: !root.pickerEnabled
            ? (root.dark ? "#2d2b2b" : "#f5f5f5")
            : (pickMa.pressed
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#353333" : "#ebebeb"))

        Text {
            visible: root.selectedCamera.length > 0
            x: 8
            width: parent.width - 24
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedCamera
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.pickerEnabled
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#5a5959" : "#bdbdbd")
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: 40
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.pickerEnabled
                    ? (root.dark ? "#e0e0e0" : "#242424")
                    : (root.dark ? "#5a5959" : "#bdbdbd")
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.6)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(8.0, 4.6)
                ctx.moveTo(2.0, 7.6)
                ctx.lineTo(5.0, 10.4)
                ctx.lineTo(8.0, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
                function onPickerEnabledChanged() { chevCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: pickMa
            anchors.fill: parent
            enabled: root.pickerEnabled
            cursorShape: root.pickerEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.pickerClicked()
        }
    }
}

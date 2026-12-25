import QtQuick
import Ambrosia

// AppKit Spectrum / Image Color Picker Pane (AppKit.framework/NSColorPickerUser.nib, 217x434).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 217
    implicitHeight: 434
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string paletteName: "Spectrum"

    signal palettePopupClicked()
    signal optionsMenuClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color wellBorder: dk ? "#343434" : "#e6e6e6"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color chevronColor: dk ? "#d6d6d6" : "#2b2b2b"
    readonly property color crosshairColor: "#7b7b7b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Palette selector popup (0, 0, 184x24)
    Rectangle {
        x: 0
        y: 0
        width: 184
        height: 24
        radius: 6
        color: palMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            text: root.paletteName
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.8, 4.4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.8, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: palMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.palettePopupClicked()
        }
    }

    // Overflow ellipsis action button (192, 0, 25x24)
    Rectangle {
        x: 192
        y: 0
        width: 25
        height: 24
        radius: 6
        color: optMa.pressed ? root.ctrlPressed : root.ctrlFill

        Row {
            anchors.centerIn: parent
            spacing: 2.5
            Repeater {
                model: 3
                Rectangle {
                    width: 2.5
                    height: 2.5
                    radius: 1.25
                    color: root.textControl
                }
            }
        }

        MouseArea {
            id: optMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.optionsMenuClicked()
        }
    }

    // Spectrum / custom image picker well (0, 34, 217x400)
    Rectangle {
        x: 0
        y: 34
        width: 217
        height: 400
        radius: 5
        color: root.wellBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 4
            color: root.wellFill

            // Centered sampling reticle crosshair
            Canvas {
                anchors.centerIn: parent
                width: 16
                height: 16
                property color ink: root.crosshairColor
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.0
                    ctx.beginPath()
                    ctx.arc(8, 8, 5, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(0.5, 8)
                    ctx.lineTo(15.5, 8)
                    ctx.moveTo(8, 0.5)
                    ctx.lineTo(8, 15.5)
                    ctx.stroke()
                }
            }
        }
    }
}

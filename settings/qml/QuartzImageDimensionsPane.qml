// QuartzImageDimensionsPane.qml — macOS 27.3 Quartz Image Dimensions & Options inspector pane
// Nib: Quartz.framework/QCPlasmaImageUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string widthValue: "0"
    property string heightValue: "0"
    property bool disableColorCorrection: false

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color boxFill: root.dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldFill: root.dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color cbOnFill: root.dark ? "#4a4848" : "#d3d3d3"
    readonly property color cbOffFill: root.dark ? "#3f3e3e" : "#dfdfdf"

    // Image Dimensions section
    Text {
        x: 26; y: 6; width: 120; height: 14
        text: "Image Dimensions"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 17; y: 18; width: 266; height: 62; radius: 10
        color: root.boxFill

        Rectangle {
            x: 36 - 17; y: 37 - 18; width: 42; height: 21; radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                text: root.widthValue
                onTextChanged: root.widthValue = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        Text {
            x: 84 - 17; y: 38 - 18; width: 14; height: 17
            text: "x"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 97 - 17; y: 37 - 18; width: 42; height: 21; radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder
            TextInput {
                x: 5; y: 0; width: parent.width - 10; height: parent.height
                text: root.heightValue
                onTextChanged: root.heightValue = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true
            }
        }

        Text {
            x: 145 - 17; y: 41 - 18; width: 80; height: 14
            text: "pixels"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Image Options section
    Text {
        x: 26; y: 94; width: 100; height: 14
        text: "Image Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 17; y: 106; width: 266; height: 41; radius: 10
        color: root.boxFill

        Rectangle {
            x: 30 - 17; y: 117 - 106; width: 14; height: 14; radius: 4
            color: root.disableColorCorrection ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: root.disableColorCorrection
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 10.0)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chkCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 49 - 17; y: 117 - 106; width: 190; height: 14
            text: "Disable Color Correction"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            x: 10; y: 8; width: 230; height: 24
            onClicked: {
                root.disableColorCorrection = !root.disableColorCorrection
                chkCanvas.requestPaint()
            }
        }
    }
}

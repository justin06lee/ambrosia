// QuartzFlameImagePane.qml — Quartz Composer Flame / Image Generator dimensions inspector pane
// Nib: QuartzComposer.framework/QCFlameImageUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string imgWidth: "0"
    property string imgHeight: "0"
    property bool disableColorCorrection: false

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color fieldText: dark ? "#fbfbfb" : "#050505"
    readonly property color cardCbOffBg: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardCbOnBg: dark ? "#4a4848" : "#d3d3d3"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Card 1: Image Dimensions (17, 18, 266x62)
    Text {
        x: 28; y: 6
        text: "Image Dimensions"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 18; width: 266; height: 62; radius: 10
        color: root.cardBg

        Rectangle {
            x: 19; y: 19; width: 42; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.imgWidth
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.fieldText
                onTextEdited: root.imgWidth = text
            }
        }
        Text {
            x: 65; y: 20; width: 16
            horizontalAlignment: Text.AlignHCenter
            text: "x"
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.labelBold
        }
        Rectangle {
            x: 80; y: 19; width: 42; height: 21; radius: 5
            color: root.fieldBg
            border.width: 1; border.color: root.fieldBorder
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6; anchors.rightMargin: 5
                verticalAlignment: TextInput.AlignVCenter
                text: root.imgHeight
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.fieldText
                onTextEdited: root.imgHeight = text
            }
        }
        Text {
            x: 128; y: 23
            text: "pixels"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelBold
        }
    }

    // Card 2: Image Options (17, 106, 266x41)
    Text {
        x: 28; y: 94
        text: "Image Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 17; y: 106; width: 266; height: 41; radius: 10
        color: root.cardBg

        Item {
            x: 13; y: 10; width: 215; height: 16
            Rectangle {
                x: 0; y: 1; width: 14; height: 14; radius: 4
                color: root.disableColorCorrection ? root.cardCbOnBg : root.cardCbOffBg
                Canvas {
                    id: ccChk
                    anchors.fill: parent
                    visible: root.disableColorCorrection
                    onVisibleChanged: requestPaint()
                    Connections {
                        target: root
                        function onDarkChanged() { ccChk.requestPaint() }
                    }
                    onPaint: {
                        const ctx = getContext("2d")
                        if (!ctx) return
                        ctx.clearRect(0, 0, width, height)
                        ctx.strokeStyle = root.checkInk
                        ctx.lineWidth = 1.65
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2)
                        ctx.lineTo(5.9, 9.9)
                        ctx.lineTo(10.6, 4.1)
                        ctx.stroke()
                    }
                }
            }
            Text {
                x: 18; y: 1
                text: "Disable Color Correction"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.labelText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.disableColorCorrection = !root.disableColorCorrection
            }
        }
    }
}

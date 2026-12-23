// macOS 27.3 Finder Get Info Name & Extension disclosure section — pixel-matched to
// InfoWindowNameView.nib (265x80) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 265
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool expanded: false
    property string titleText: "Name & Extension:"
    property string fileName: ""
    property bool hideExtension: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#e3e2e2" : "#212121"
    readonly property color chevColor: dark ? "#808080" : "#bfbfbf"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: nameChev
        x: 7
        y: 3
        width: 13
        height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.chevColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (root.expanded) {
                ctx.moveTo(3.0, 4.5)
                ctx.lineTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.5)
            } else {
                ctx.moveTo(4.5, 3.0)
                ctx.lineTo(8.2, 6.5)
                ctx.lineTo(4.5, 10.0)
            }
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { nameChev.requestPaint() }
            function onExpandedChanged() { nameChev.requestPaint() }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 22
        y: 2.5
        width: 120
        height: 14
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.titleColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 11
        y: 23
        width: 243
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.fileName
            onTextEdited: root.fileName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.titleColor
            clip: true
        }
    }

    Item {
        x: 16
        y: 57
        width: 120
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.hideExtension ? root.chkOn : root.chkOff
            Canvas {
                id: hideChk
                anchors.fill: parent
                visible: root.hideExtension
                property color ink: root.chkGlyph
                onInkChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.9); ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 19
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Hide extension"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.titleColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.hideExtension = !root.hideExtension
        }
    }

    // Bottom horizontal separator
    Rectangle {
        x: 0
        y: 78.5
        width: 265
        height: 1
        color: root.sepColor
    }
}

import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreAudioKit.framework AUGenericViewIntegerParameterCell.nib (414x46)
// Audio Unit indexed/integer popup parameter cell.
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string parameterName: "Label"
    property var options: ["Item 1", "Item 2", "Item 3"]
    property int selectedIndex: 0

    signal selectionChanged(int index)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color popupText: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color chevronColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 0
        width: 414
        height: 16
        text: root.parameterName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    // Small NSPopUpButton (2, 22, 73x20, r=5)
    Rectangle {
        x: 2
        y: 22
        width: 73
        height: 20
        radius: 5
        color: popMa.pressed ? root.popupPressed : root.popupFill

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24
            text: root.options[root.selectedIndex] || ""
            color: root.popupText
            font.family: Theme.uiFont
            font.pixelSize: 11
            elide: Text.ElideRight
        }

        Canvas {
            id: chev
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4)
                ctx.lineTo(4.0, 2.2)
                ctx.lineTo(6.2, 4.4)
                ctx.moveTo(1.8, 7.6)
                ctx.lineTo(4.0, 9.8)
                ctx.lineTo(6.2, 7.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: {
                root.selectedIndex = (root.selectedIndex + 1) % root.options.length
                root.selectionChanged(root.selectedIndex)
            }
        }
    }
}

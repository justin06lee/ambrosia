// ContactCollectionFieldRow.qml — macOS 27.3 Contacts card collection attribute row
// Nib: AddressBook.framework/CollectionRowView.nib (403x80)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 403
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string rowLabel: "Label"
    property string buttonTitle: "Button"
    property string fieldValue: "Value"

    signal buttonClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    Text {
        x: 0; y: 32; width: 37
        text: root.rowLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 41; y: 28; width: 62; height: 24; radius: 6
        color: btnMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.buttonTitle
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.controlTextColor
        }
        MouseArea {
            id: btnMa
            anchors.fill: parent
            onClicked: root.buttonClicked()
        }
    }

    // Outer-1pt field (px x=220..314 -> x=110, w=47.5; px y=54..105 -> y=27, h=26)
    Canvas {
        id: valBox
        x: 110; y: 27; width: 48; height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 46.5, 25.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { valBox.requestPaint() }
        }

        Text {
            x: 5; y: 5; width: 38
            text: root.fieldValue
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }
    }
}

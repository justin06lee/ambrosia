import QtQuick
import Ambrosia

// Contacts Smart Group Within Interval row, pixel-matched to macOS 27.3
// AddressBook.framework ABSmartGroupWithinInterval.nib (287×30 pt).
Rectangle {
    id: root

    implicitWidth: 287
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string countText: ""
    onCountTextChanged: if (countInput.text !== countText) countInput.text = countText
    property string unitText: "days"

    readonly property color labelInk: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        x: 3; y: 1; width: 149; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: countInput
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.countText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.countText = text
        }
    }

    Rectangle {
        x: 158; y: 2; width: 128; height: 24; radius: 7; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.unitText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property color ink: root.dark ? "#d8d8d8" : "#222222"
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }
}

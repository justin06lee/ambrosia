// Contacts Picker Capsule Search Field (macOS 27.3 CNContactPicker.nib, 352×22 pt)
// 352x22 pt full-capsule search field with magnifying glass icon and editable input.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 352
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias text: input.text
    property string placeholderText: "Search"

    signal searchSubmitted(string query)

    readonly property color outerBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color borderColor: dark ? "#383636" : "#d9d9d9"
    readonly property color iconColor: dark ? "#9e9e9e" : "#777777"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    onDarkChanged: lensCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.outerBg
    }

    // Capsule body (clipped 1pt top/bottom to match macOS 27.3 NSSearchField clip)
    Rectangle {
        x: 0; y: -1; width: 352; height: 24; radius: 12
        color: root.fieldBg
        border.width: 1
        border.color: root.borderColor
    }

    // Magnifying glass glyph (x=7.5..20, y=5..17.5)
    Canvas {
        id: lensCanvas
        x: 6; y: 3; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.iconColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(6.5, 6.75, 4.1, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9.6, 9.85)
            ctx.lineTo(13.25, 13.5)
            ctx.stroke()
        }
    }

    Text {
        visible: input.text.length === 0
        x: 24.5
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        text: root.placeholderText
        color: root.iconColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    TextInput {
        id: input
        x: 24.5
        width: parent.width - 36
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        clip: true
        onAccepted: root.searchSubmitted(text)
    }
}

// Contacts Picker Capsule Search Field (macOS 26 CNContactPicker-view-352x22)
// 352x24 pt full-capsule search field with magnifying glass icon and editable input.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 352
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias text: input.text
    property string placeholderText: "Search"

    signal searchSubmitted(string query)

    readonly property color outerBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color borderColor: dark ? "#333333" : "#d1d1d1"
    readonly property color iconColor: dark ? "#9e9e9e" : "#767676"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    onDarkChanged: lensCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.outerBg
    }

    // Capsule body (clipped 1pt top/bottom to match macOS 26 NSSearchField clip)
    Rectangle {
        x: 0; y: -1; width: 352; height: 26; radius: 13
        color: root.fieldBg
        border.width: 1
        border.color: root.borderColor
    }

    // Magnifying glass glyph (x=7.5..20, y=6..18.5)
    Canvas {
        id: lensCanvas
        x: 6; y: 4; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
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

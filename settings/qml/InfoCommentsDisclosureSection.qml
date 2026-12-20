// InfoCommentsDisclosureSection — Get Info Spotlight comments disclosure section (macOS 27.3 Finder InfoWindowCommentsView.nib, 265x75).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool expanded: false
    property string commentsText: ""

    readonly property color chevronInk: dark ? "#808080" : "#bfbfbf"
    readonly property color labelInk: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color dividerInk: dark ? "#474646" : "#eaeaea"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e9e9e9"

    // Disclosure chevron
    Canvas {
        id: disclosureArrow
        x: 7
        y: 3
        width: 13
        height: 13
        property bool darkMode: root.dark
        property bool isOpen: root.expanded
        onDarkModeChanged: requestPaint()
        onIsOpenChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = root.chevronInk
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (isOpen) {
                ctx.moveTo(3, 4.5); ctx.lineTo(6.5, 8); ctx.lineTo(10, 4.5)
            } else {
                ctx.moveTo(5, 2.5); ctx.lineTo(8.5, 6); ctx.lineTo(5, 9.5)
            }
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 22
        y: 2.5
        width: 64
        height: 14
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 4
        y: 24
        width: 257
        height: 46
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 3
            text: root.commentsText
            onTextChanged: root.commentsText = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    // Bottom separator hairline
    Rectangle {
        x: 0
        y: 73.5
        width: root.width
        height: 1
        color: root.dividerInk
    }
}

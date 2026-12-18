// InfoCommentsDisclosureSection — Get Info Spotlight comments disclosure section (macOS 26 InfoWindowCommentsView-view-265x75).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 75
    width: 265
    height: 75
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool expanded: false
    property string commentsText: ""

    readonly property color chevronInk: Theme.dark ? "#808080" : "#bfbfbf"
    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color dividerInk: Theme.dark ? "#393939" : "#dddddd"

    // Disclosure chevron
    Canvas {
        id: disclosureArrow
        x: 7
        y: 3
        width: 13
        height: 13
        property bool darkMode: Theme.dark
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

    TextEdit {
        visible: root.expanded
        x: 5
        y: 25
        width: 255
        height: 44
        text: root.commentsText
        onTextChanged: root.commentsText = text
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        wrapMode: TextEdit.Wrap
        clip: true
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

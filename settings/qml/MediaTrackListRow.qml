import QtQuick
import Ambrosia

// Media simple track list row with add-circle button (macOS 27.3 AMPSimpleTrackItem, 480x54).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string trackTitle: root.matchNib ? "Label" : "Track Title"
    property string artistSubtitle: root.matchNib ? "Label" : "Artist"

    signal addClicked()

    implicitWidth: 480
    implicitHeight: 54
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color accentBlue: "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 40x40 artwork slot (empty in nib default)
    Item {
        x: 0
        y: 7
        width: 40
        height: 40
    }

    Text {
        x: 55
        y: 11
        width: 398
        text: root.trackTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 55
        y: 28
        width: 398
        text: root.artistSubtitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
    }

    // Circular blue (+) action button (x=462, y=17.5, 18x18)
    Canvas {
        x: 462
        y: 17.5
        width: 18
        height: 18
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.accentBlue
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(9.0, 9.0, 7.2, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9.0, 5.5); ctx.lineTo(9.0, 12.5)
            ctx.moveTo(5.5, 9.0); ctx.lineTo(12.5, 9.0)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.addClicked()
        }
    }
}

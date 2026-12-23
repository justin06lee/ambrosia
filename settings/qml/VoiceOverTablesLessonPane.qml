import QtQuick
import Ambrosia

// VoiceOver interactive training lesson: Navigate in Tables 3-column table practice (macOS 27.3 NavigatingTables, 726x705).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string lessonTitle: "Navigate in Tables"

    implicitWidth: 726
    implicitHeight: 705
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color bannerBg: "#cbd8ff"
    readonly property color cardBg: "#ddfee9"
    readonly property color cardRim: root.dark ? "#353535" : "#e5e5e5"
    readonly property color bezelStroke: root.dark ? "#6a6969" : "#d3d3d3"
    readonly property color tblBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblTopLine: root.dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: root.dark ? "#383838" : "#e5e5e5"
    readonly property color colDiv: root.dark ? "#424242" : "#e5e5e5"
    readonly property color hdrInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color cornerBox: root.dark ? "#2b2b2b" : "#fafafa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Blue header banner (x=20, y=20, w=686, h=60)
    Rectangle {
        x: 20
        y: 20
        width: 686
        height: 60
        color: root.bannerBg
        border.width: 1
        border.color: root.cardRim

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 1
            text: root.lessonTitle
            color: "#ffffff"
            font.family: Theme.uiFont
            font.pixelSize: 38
        }
    }

    // Top & bottom beveled bezel groove frame (x=17, y=85, w=692, h=603)
    Canvas {
        x: 17
        y: 85
        width: 692
        height: 603
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(2, 8); ctx.quadraticCurveTo(2, 2, 8, 2); ctx.lineTo(width - 8, 2); ctx.quadraticCurveTo(width - 2, 2, width - 2, 8)
            ctx.stroke()

            ctx.fillStyle = root.dark ? "#232121" : "#d3d3d3"
            ctx.fillRect(3, 3, width - 6, 1)
            ctx.fillStyle = root.dark ? "#2c2a2a" : "#f3f3f3"
            ctx.fillRect(3, 4, width - 6, 4)

            ctx.fillStyle = root.dark ? "#2d2b2b" : "#f5f5f5"
            ctx.fillRect(3, height - 8, width - 6, 4)
            ctx.fillStyle = root.dark ? "#252323" : "#e3e3e3"
            ctx.fillRect(3, height - 4, width - 6, 1)

            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(2, height - 8); ctx.quadraticCurveTo(2, height - 2, 8, height - 2); ctx.lineTo(width - 8, height - 2); ctx.quadraticCurveTo(width - 2, height - 2, width - 2, height - 8)
            ctx.stroke()
        }
    }

    // Mint instruction card (x=40, y=108, w=646, h=429)
    Rectangle {
        x: 40
        y: 108
        width: 646
        height: 429
        color: root.cardBg
        border.width: 1
        border.color: root.cardRim
    }

    // Bordered 3-column practice table (x=173, y=545, w=380, h=120)
    Rectangle {
        x: 173
        y: 545
        width: 380
        height: 120
        color: root.tblBg
        border.width: 1
        border.color: root.cardRim

        // Backdrop top hairline
        Rectangle { x: 1; y: 1; width: 378; height: 1; color: root.tblTopLine }

        // Header row (h=28)
        Rectangle {
            x: 1; y: 1; width: 378; height: 28; color: root.tblBg

            Text { x: 10; y: 7; text: "Index"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold }
            Rectangle { x: 53; y: 6.5; width: 1; height: 15; color: root.colDiv }

            Text { x: 60; y: 7; text: "Language"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold }
            Rectangle { x: 263; y: 6.5; width: 1; height: 15; color: root.colDiv }

            Text { x: 270; y: 7; width: 88; elide: Text.ElideRight; text: "Character Count"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold }
            Rectangle { x: 360; y: 6.5; width: 1; height: 15; color: root.colDiv }
        }

        // Header bottom rule
        Rectangle { x: 1; y: 28; width: 378; height: 1; color: root.hdrRule }

        // Bottom-right scroller corner square (15x15)
        Rectangle {
            x: 363
            y: 103
            width: 15
            height: 15
            color: root.cornerBox
        }
    }
}

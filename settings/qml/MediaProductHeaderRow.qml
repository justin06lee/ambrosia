import QtQuick
import Ambrosia

// Media product header lockup with rating stars & cloud/more actions (macOS 27.3 ProductHeaderLockup, 885x75).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: root.matchNib ? "Title (Multiline; DO NOT LOCALIZE)" : "Album Title"
    property string subtitleText: root.matchNib ? "Multiline Label" : "Artist Name"
    property string metaLabel: root.matchNib ? "Label" : "Rating"
    property int rating: 2

    signal downloadRequested()
    signal moreRequested()

    implicitWidth: 885
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color accentBlue: "#007aff"
    readonly property color mutedStar: root.dark ? "#2c3d52" : "#d4e4f7"
    readonly property color pillBorder: root.dark ? "#353333" : "#e0e0e0"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: 815
        text: root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 17
    }

    Text {
        x: 0
        y: 22.5
        width: 815
        text: root.subtitleText
        color: root.accentBlue
        font.family: Theme.uiFont
        font.pixelSize: 17
    }

    Text {
        x: 0
        y: 45
        text: root.metaLabel
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // 5-star rating indicator (x=36.5, y=45, w=60, h=14)
    Canvas {
        x: 36.5
        y: 45
        width: 60
        height: 14
        property int cRating: root.rating
        property bool cDark: root.dark
        onCRatingChanged: requestPaint()
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            for (var i = 0; i < 5; i++) {
                var cx = 6 + i * 12
                var cy = 7
                var outerR = 5.2
                var innerR = 2.2
                ctx.beginPath()
                for (var p = 0; p < 10; p++) {
                    var r = (p % 2 === 0) ? outerR : innerR
                    var a = -Math.PI / 2 + p * Math.PI / 5
                    var px = cx + Math.cos(a) * r
                    var py = cy + Math.sin(a) * r
                    if (p === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.closePath()
                ctx.fillStyle = (i < cRating) ? root.accentBlue : root.mutedStar
                ctx.fill()
            }
        }
    }

    // Cloud download button (x=818, y=11, w=30, h=23)
    Rectangle {
        x: 818
        y: 11
        width: 30
        height: 23
        radius: 5
        color: "transparent"
        border.width: 1
        border.color: root.pillBorder

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.accentBlue
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Cloud contour
                ctx.beginPath()
                ctx.moveTo(11.5, 14.8)
                ctx.arc(10.5, 12.2, 2.7, Math.PI * 0.5, Math.PI * 1.45)
                ctx.arc(15.0, 9.2, 3.6, Math.PI * 1.15, Math.PI * 1.95)
                ctx.arc(19.5, 12.2, 2.7, Math.PI * 1.55, Math.PI * 0.5)
                ctx.lineTo(18.5, 14.8)
                ctx.stroke()
                // Down arrow
                ctx.beginPath()
                ctx.moveTo(15.0, 11.5); ctx.lineTo(15.0, 17.5)
                ctx.moveTo(12.8, 15.3); ctx.lineTo(15.0, 17.5); ctx.lineTo(17.2, 15.3)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; onClicked: root.downloadRequested() }
    }

    // Ellipsis more button (x=856, y=11, w=30, h=23)
    Rectangle {
        x: 856
        y: 11
        width: 30
        height: 23
        radius: 5
        color: "transparent"
        border.width: 1
        border.color: root.pillBorder

        Canvas {
            anchors.fill: parent
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.accentBlue
                var xs = [10.5, 15.0, 19.5]
                for (var i = 0; i < 3; i++) {
                    ctx.beginPath()
                    ctx.arc(xs[i], 11.5, 1.35, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }

        MouseArea { anchors.fill: parent; onClicked: root.moreRequested() }
    }

    // Bottom separator rule
    Rectangle {
        x: 0
        y: 73.5
        width: 885
        height: 1
        color: root.ruleColor
    }
}

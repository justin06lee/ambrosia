import QtQuick
import Ambrosia

// VoiceOver interactive training lesson: Interact with Elements toolbar practice (macOS 27.3 InteractingElements, 726x480).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string lessonTitle: "Interact with Elements"

    signal actionTriggered(string actionName)

    implicitWidth: 726
    implicitHeight: 480
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color bannerBg: "#cbd8ff"
    readonly property color cardBg: "#ddfee9"
    readonly property color cardRim: root.dark ? "#353535" : "#e5e5e5"
    readonly property color bezelStroke: root.dark ? "#6a6969" : "#d3d3d3"
    readonly property color tbInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color tbDiv: root.dark ? "#3f3d3d" : "#e5e5e5"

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

    // Top & bottom beveled bezel groove frame (x=17, y=85, w=692, h=378)
    Canvas {
        x: 17
        y: 85
        width: 692
        height: 378
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Top beveled band (y=1..8 inside 85..93)
            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(2, 8); ctx.quadraticCurveTo(2, 2, 8, 2); ctx.lineTo(width - 8, 2); ctx.quadraticCurveTo(width - 2, 2, width - 2, 8)
            ctx.stroke()

            ctx.fillStyle = root.dark ? "#232121" : "#d3d3d3"
            ctx.fillRect(3, 3, width - 6, 1)
            ctx.fillStyle = root.dark ? "#2c2a2a" : "#f3f3f3"
            ctx.fillRect(3, 4, width - 6, 4)

            // Bottom beveled band (y=370..377 inside 455..462)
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

    // Mint instruction card (x=40, y=108, w=646, h=278)
    Rectangle {
        x: 40
        y: 108
        width: 646
        height: 278
        color: root.cardBg
        border.width: 1
        border.color: root.cardRim
    }

    // Practice toolbar dividers
    Rectangle { x: 241; y: 400; width: 1; height: 34; color: root.tbDiv }
    Rectangle { x: 494; y: 400; width: 1; height: 34; color: root.tbDiv }

    // 1. Get Mail (original Ambrosia open-envelope icon)
    Item {
        x: 174.5; y: 400; width: 52; height: 35
        Canvas {
            x: 11.5; y: 0; width: 29; height: 20
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                // Open envelope flap & paper
                ctx.fillStyle = "#d8dce0"
                ctx.beginPath(); ctx.moveTo(5, 8); ctx.lineTo(14.5, 2); ctx.lineTo(24, 8); ctx.closePath(); ctx.fill()
                ctx.fillStyle = "#62b5f5"
                ctx.fillRect(9, 6, 11, 7)
                // White envelope front
                ctx.fillStyle = "#ffffff"
                ctx.strokeStyle = "#8a8d91"; ctx.lineWidth = 0.8
                ctx.beginPath(); ctx.roundedRect(5, 8, 19, 10.5, 1, 1); ctx.fill(); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(5.5, 8.5); ctx.lineTo(14.5, 14.5); ctx.lineTo(23.5, 8.5); ctx.stroke()
            }
        }
        Text { x: 0; y: 22; width: 52; horizontalAlignment: Text.AlignHCenter; text: "Get Mail"; color: root.tbInk; font.family: Theme.uiFont; font.pixelSize: 10 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionTriggered("Get Mail") }
    }

    // 2. New Message (original Ambrosia paper + amber pencil icon)
    Item {
        x: 255.5; y: 400; width: 80; height: 35
        Canvas {
            x: 25.5; y: 0; width: 29; height: 20
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#ffffff"; ctx.strokeStyle = "#8a8d91"; ctx.lineWidth = 0.8
                ctx.beginPath(); ctx.roundedRect(7, 3, 13, 15, 1.2, 1.2); ctx.fill(); ctx.stroke()
                // Diagonal pencil
                ctx.strokeStyle = "#f2b830"; ctx.lineWidth = 3.0; ctx.lineCap = "round"
                ctx.beginPath(); ctx.moveTo(22.5, 4.5); ctx.lineTo(14.5, 13.5); ctx.stroke()
                ctx.fillStyle = "#555555"
                ctx.beginPath(); ctx.moveTo(13.5, 14.5); ctx.lineTo(15.5, 13.8); ctx.lineTo(14.2, 12.2); ctx.closePath(); ctx.fill()
            }
        }
        Text { x: 0; y: 22; width: 80; horizontalAlignment: Text.AlignHCenter; text: "New Message"; color: root.tbInk; font.family: Theme.uiFont; font.pixelSize: 10 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionTriggered("New Message") }
    }

    // 3. New Note (original Ambrosia yellow notepad icon)
    Item {
        x: 346.5; y: 400; width: 60; height: 35
        Canvas {
            x: 15.5; y: 0; width: 29; height: 20
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = "#fae47a"; ctx.strokeStyle = "#b59630"; ctx.lineWidth = 0.8
                ctx.beginPath(); ctx.roundedRect(8, 3, 13, 15, 1.5, 1.5); ctx.fill(); ctx.stroke()
                ctx.fillStyle = "#7a5832"
                ctx.beginPath(); ctx.roundedRect(8, 3, 13, 3.6, 1.2, 1.2); ctx.fill()
                ctx.strokeStyle = "#e0c65c"; ctx.lineWidth = 0.7
                ctx.beginPath(); ctx.moveTo(9.5, 9.5); ctx.lineTo(19.5, 9.5); ctx.moveTo(9.5, 12.5); ctx.lineTo(19.5, 12.5); ctx.moveTo(9.5, 15.5); ctx.lineTo(19.5, 15.5); ctx.stroke()
            }
        }
        Text { x: 0; y: 22; width: 60; horizontalAlignment: Text.AlignHCenter; text: "New Note"; color: root.tbInk; font.family: Theme.uiFont; font.pixelSize: 10 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionTriggered("New Note") }
    }

    // 4. New Todo (original Ambrosia golden checkmark icon)
    Item {
        x: 416.5; y: 400; width: 60; height: 35
        Canvas {
            x: 15.5; y: 0; width: 29; height: 20
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = "#f2be35"; ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(8.5, 10.5); ctx.lineTo(13.0, 16.0); ctx.lineTo(20.5, 4.0); ctx.stroke()
            }
        }
        Text { x: 0; y: 22; width: 60; horizontalAlignment: Text.AlignHCenter; text: "New Todo"; color: root.tbInk; font.family: Theme.uiFont; font.pixelSize: 10 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionTriggered("New Todo") }
    }

    // 5. Colors (original Ambrosia spectrum color wheel icon)
    Item {
        x: 506.5; y: 400; width: 44; height: 35
        Canvas {
            x: 7.5; y: 0; width: 29; height: 20
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cols = ["#ff5252", "#ffb74d", "#fff176", "#81c784", "#4fc3f7", "#ba68c8"]
                for (var i = 0; i < 6; i++) {
                    var a0 = i * Math.PI / 3, a1 = (i + 1) * Math.PI / 3
                    ctx.beginPath()
                    ctx.moveTo(14.5, 10)
                    ctx.arc(14.5, 10, 7.5, a0, a1)
                    ctx.closePath()
                    ctx.fillStyle = cols[i]
                    ctx.fill()
                }
                var rad = ctx.createRadialGradient(14.5, 10, 0, 14.5, 10, 7.5)
                rad.addColorStop(0.0, "rgba(255,255,255,0.85)")
                rad.addColorStop(0.65, "rgba(255,255,255,0.0)")
                ctx.fillStyle = rad
                ctx.beginPath(); ctx.arc(14.5, 10, 7.5, 0, Math.PI * 2); ctx.fill()
            }
        }
        Text { x: 0; y: 22; width: 44; horizontalAlignment: Text.AlignHCenter; text: "Colors"; color: root.tbInk; font.family: Theme.uiFont; font.pixelSize: 10 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionTriggered("Colors") }
    }
}

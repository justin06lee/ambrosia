// macOS 27.3 Safari Saved Credit Cards editor sheet (SafariSharedUI / Safari).
// Pixel-matched against macOS 27.3 CreditCardDataEditor-view-625x450 (625×450 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 625
    implicitHeight: 450
    width: implicitWidth
    height: implicitHeight

    signal addCardRequested()
    signal removeCardRequested()
    signal doneRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color emptyTextColor: dark ? "#dad9d9" : "#515151"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    onDarkChanged: segIcons.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left saved cards list well (x:20 y:30 w:187 h:350)
    Rectangle {
        x: 20
        y: 30
        width: 187
        height: 350
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Right card detail rounded box (x:215 y:30 w:390 h:350 r:10)
    Rectangle {
        x: 215
        y: 30
        width: 390
        height: 350
        radius: 10
        color: root.cardFill

        Text {
            x: 0
            y: 166
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "No Saved Credit Cards"
            color: root.emptyTextColor
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }
    }

    // Add / Remove segmented control (x:20 y:390 w:64 h:24 r:6)
    Rectangle {
        x: 20
        y: 390
        width: 64
        height: 24
        radius: 6
        color: root.btnFill

        Rectangle {
            x: 32
            y: 5
            width: 1
            height: 14
            color: root.segDiv
        }

        Canvas {
            id: segIcons
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.textColor.toString()
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                // Plus (center 16, 12)
                ctx.beginPath()
                ctx.moveTo(11.0, 12.0)
                ctx.lineTo(21.0, 12.0)
                ctx.moveTo(16.0, 7.0)
                ctx.lineTo(16.0, 17.0)
                // Minus (center 48, 12)
                ctx.moveTo(43.0, 12.0)
                ctx.lineTo(53.0, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 32
            onClicked: root.addCardRequested()
        }
        MouseArea {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 32
            onClicked: root.removeCardRequested()
        }
    }

    // Done button (x:529 y:403 w:76 h:24)
    Rectangle {
        x: 529
        y: 403
        width: 76
        height: 24
        radius: 6
        color: doneArea.pressed ? root.btnPressed : root.btnFill

        Text { anchors.centerIn: parent; text: "Done"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: doneArea; anchors.fill: parent; onClicked: root.doneRequested() }
    }
}

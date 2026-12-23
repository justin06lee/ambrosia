import QtQuick
import Ambrosia

// macOS 27.3 ParentalControls.app MultipleRestrictions.nib (543x314):
// Screen Time multi-website restriction sheet with Application/Address table, Add Selected Websites, and OK.
Item {
    id: root
    implicitWidth: 543
    implicitHeight: 314

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<NO LOC>" : "Restricted Websites"
    property string noticeText: "Screen Time restricts access to secure websites. To add the selected websites to your approved list, click Add Selected Websites."

    signal addSelectedClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color topEdgeBlend: dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrDiv: dark ? "#424242" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 + 32x32 badged folder emblem (x=20, y=20)
    Canvas {
        x: 20
        y: 20
        width: 72
        height: 72
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            function drawFolder(ox, oy, scale) {
                ctx.save()
                ctx.translate(ox, oy)
                ctx.scale(scale, scale)
                ctx.fillStyle = "#48b6ee"
                ctx.beginPath()
                ctx.roundedRect(3, 8, 22, 12, 3, 3)
                ctx.fill()
                ctx.beginPath()
                ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
                ctx.fill()

                var grad = ctx.createLinearGradient(0, 17, 0, 55)
                grad.addColorStop(0.0, "#66cdfc")
                grad.addColorStop(1.0, "#47baf3")
                ctx.fillStyle = grad
                ctx.beginPath()
                ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
                ctx.fill()

                ctx.beginPath()
                ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
                ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
                ctx.fill()
                ctx.lineWidth = 0.8
                ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
                ctx.stroke()

                ctx.fillStyle = "#1a1a1a"
                ctx.beginPath()
                ctx.moveTo(6.8, 56.2)
                ctx.quadraticCurveTo(6.8, 50.8, 10.6, 50.4)
                ctx.lineTo(10.6, 48.2)
                ctx.lineTo(14.5, 51.3)
                ctx.lineTo(10.6, 54.4)
                ctx.lineTo(10.6, 52.3)
                ctx.quadraticCurveTo(8.2, 52.5, 7.6, 56.2)
                ctx.closePath()
                ctx.fill()
                ctx.restore()
            }

            drawFolder(0, 0, 1.0)
            drawFolder(37, 37, 0.5)
        }
    }

    Text {
        x: 108
        y: 20
        width: 415
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    // Bordered table with header (x=108, y=47, w=415, h=170)
    Rectangle {
        x: 108
        y: 47
        width: 415
        height: 170
        color: root.wellBg
        border.width: 1
        border.color: root.tableBorder

        // Top pocket blend edge (y=0 inside table)
        Rectangle {
            x: 0
            y: 0
            width: parent.width - 1
            height: 1
            color: root.topEdgeBlend
        }

        // Header bottom rule (y=28 -> global 75) & sub-rule (y=29 -> global 76)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.hdrRule
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 1
            color: root.hdrSubRule
        }

        // Column header vertical dividers (global x=142, 261, 492 -> local x=34, 153, 384)
        Rectangle { x: 34;  y: 7; width: 1; height: 15; color: root.hdrDiv }
        Rectangle { x: 153; y: 7; width: 1; height: 15; color: root.hdrDiv }
        Rectangle { x: 384; y: 7; width: 1; height: 15; color: root.hdrDiv }

        Text {
            x: 40
            y: 8
            text: "Application"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }

        Text {
            x: 159
            y: 8
            text: "Address"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    Text {
        x: 108
        y: 225
        width: 415
        text: root.noticeText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Add Selected Websites button (x=261.5, y=271, w=164.5, h=24)
    Rectangle {
        x: 261.5
        y: 271
        width: 164.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Add Selected Websites"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addSelectedClicked()
        }
    }

    // OK button (x=438, y=271, w=84, h=24)
    Rectangle {
        x: 438
        y: 271
        width: 84
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}

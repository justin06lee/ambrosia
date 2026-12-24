import QtQuick
import Ambrosia

// Preview Assign ColorSync Profile to Image Sheet (PVProfileSelector.nib, 554x137 default).
// Pixel-matched against macOS 27.3 Golden Gate Preview.app in Dark and Light.
Item {
    id: root
    implicitWidth: 554
    implicitHeight: 137
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string heading: "Assign ColorSync Profile to Image"
    property var profiles: ["Existing Profile in Image", "Display P3", "sRGB IEC61966-2.1", "Generic RGB Profile", "Adobe RGB (1998)"]
    property int profileIndex: 0

    signal cancelled()
    signal accepted(int profileIndex, string profileName)

    readonly property color bgColor: dk ? "#322e2a" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#1d1d1d"
    readonly property color textControl: dk ? "#e5e5e4" : "#242424"
    readonly property color ctrlFill: dk ? "#45413d" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#524e49" : "#dadada"

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: root.width - 40
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 18
        y: 59
        width: 111
        height: 16
        text: "ColorSync Profile:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 400
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 149.5
        y: 55
        width: root.width - 169.5
        height: 24
        radius: 6
        color: profMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.profiles[root.profileIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: profChev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e5e5e4" : "#242424"
                ctx.lineWidth = 1.65
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: profMa
            anchors.fill: parent
            onClicked: root.profileIndex = (root.profileIndex + 1) % root.profiles.length
        }
    }

    Rectangle {
        x: root.width - 164
        y: 93
        width: 66
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: root.width - 86
        y: 93
        width: 66
        height: 24
        radius: 7
        color: okMa.pressed ? Theme.accent.pressed : (Theme.accentName === "blue" ? "#0078fb" : Theme.accent.bg)

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 500
            font.variableAxes: ({ "opsz": 13 })
            color: "#ffffff"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.profileIndex, root.profiles[root.profileIndex] || "")
        }
    }
}

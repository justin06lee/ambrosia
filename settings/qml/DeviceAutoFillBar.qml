// macOS 27.3 Device Music AutoFill placard bar — pixel-matched to
// DeviceAutofillPlacardViewController.nib (538×44 pt) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 538
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property int playlistIndex: 0
    property var playlists: ["Playlist 1", "Playlist 2", "Playlist 3"]

    signal settingsClicked()
    signal autoFillClicked(string playlist)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 14
        width: 88
        height: 16
        text: "AutoFill From:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Playlist popup
    Rectangle {
        x: 113.5
        y: 10
        width: 102.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            y: 0
            width: 72
            height: 24
            text: root.playlists[root.playlistIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: playlistChevron
            x: 84
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.25, 1.25)
                ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 8.0)
                ctx.lineTo(5.25, 11.25)
                ctx.lineTo(8.5, 8.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { playlistChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.playlistIndex = (root.playlistIndex + 1) % root.playlists.length
        }
    }

    // Settings... button
    Rectangle {
        x: 349.5
        y: 10
        width: 84.5
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Settings..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.settingsClicked()
        }
    }

    // AutoFill button
    Rectangle {
        x: 449
        y: 10
        width: 69
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "AutoFill"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.autoFillClicked(root.playlists[root.playlistIndex])
        }
    }
}

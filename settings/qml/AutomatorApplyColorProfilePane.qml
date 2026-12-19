import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 389
    implicitHeight: 182
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property var profiles: ["None", "sRGB IEC61966-2.1", "Display P3", "Generic RGB Profile", "Generic Gray Profile"]
    property int profileIndex: 0
    property bool preserveColorSpace: false
    property bool preserveEnabled: false
    signal profileSelected(int index, string name)
    signal previewClicked()

    onDkChanged: {
        downChv.requestPaint()
        triCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10
        y: 19
        text: "Profile:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 47.5
        y: 16
        width: 67.5
        height: 20
        radius: 5
        color: popArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            elide: Text.ElideRight
            text: root.profiles[root.profileIndex] || ""
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        Canvas {
            id: downChv
            x: parent.width - 16
            y: 5
            width: 10
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.6)
                ctx.lineTo(5.0, 6.6)
                ctx.lineTo(8.0, 3.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.profileIndex = (root.profileIndex + 1) % root.profiles.length
                root.preserveEnabled = root.profileIndex > 0
                root.profileSelected(root.profileIndex, root.profiles[root.profileIndex])
            }
        }
    }

    // Preserve original color space checkbox (disabled when Profile == None)
    Item {
        x: 204.5
        y: 18
        width: 175
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.preserveEnabled
                   ? (root.preserveColorSpace
                      ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                      : (root.dk ? "#343434" : "#dedede"))
                   : (root.dk ? "#292929" : "#e9e9e9")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Preserve original color space"
            color: root.preserveEnabled
                   ? (root.dk ? "#dddddd" : "#262626")
                   : (root.dk ? "#565656" : "#b6b6b6")
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.preserveEnabled
            onClicked: root.preserveColorSpace = !root.preserveColorSpace
        }
    }

    // Centered hollow right-pointing preview triangle
    Canvas {
        id: triCanvas
        x: 187
        y: 102
        width: 12
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = root.dk ? "#fafafa" : "#060606"
            ctx.lineWidth = 1.25
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(2.0, 1.5)
            ctx.lineTo(10.0, 5.75)
            ctx.lineTo(2.0, 10.0)
            ctx.closePath()
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewClicked()
        }
    }
}

import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 389
    implicitHeight: 182
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var profiles: ["None", "sRGB IEC61966-2.1", "Display P3", "Generic RGB Profile", "Generic Gray Profile"]
    property int profileIndex: 0
    property bool preserveColorSpace: false
    property bool preserveEnabled: false
    signal profileSelected(int index, string name)
    signal previewClicked()

    onDarkChanged: {
        downChv.requestPaint()
        triCanvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 19
        text: "Profile:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 47.5
        y: 16
        width: 67.5
        height: 20
        radius: 5
        color: popArea.pressed
               ? (root.dark ? "#454343" : "#dcdcdc")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            elide: Text.ElideRight
            text: root.profiles[root.profileIndex] || ""
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: downChv
            x: parent.width - 16
            y: 5
            width: 10
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
        x: 207
        y: 18
        width: 175
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.preserveEnabled
                   ? (root.preserveColorSpace
                      ? (root.dark ? "#434141" : "#dbdbdb")
                      : (root.dark ? "#393838" : "#e6e6e6"))
                   : (root.dark ? "#2f2d2d" : "#f2f2f2")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: "Preserve original color space"
            color: root.preserveEnabled
                   ? (root.dark ? "#dedddd" : "#272727")
                   : (root.dark ? "#6d6d6d" : "#c3c3c3")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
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
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#fafafa" : "#060606"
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

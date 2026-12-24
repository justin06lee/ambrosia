import QtQuick
import Ambrosia

// Finder Get Info Open With Section (Finder.app/InfoWindowOpenWithView.nib, 265x113).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 113
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string selectedApp: ""

    signal appPopupClicked()
    signal changeAllClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color chevronColor: dk ? "#909090" : "#757575"
    readonly property color popChevron: dk ? "#d6d6d6" : "#2b2b2b"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        x: 7
        y: 3
        width: 13
        height: 13
        property color ink: root.chevronColor
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.6, 3.0)
            ctx.lineTo(8.4, 6.5)
            ctx.lineTo(4.6, 10.0)
            ctx.stroke()
        }
    }

    Text {
        x: 22
        y: 2.5
        height: 14
        text: "Open with:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // App selector popup (15, 24, 235x20)
    Rectangle {
        x: 15
        y: 24
        width: 235
        height: 20
        radius: 5
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedApp
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.popChevron
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 10
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.8); ctx.lineTo(4.5, 1.5); ctx.lineTo(7.0, 3.8)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 6.2); ctx.lineTo(4.5, 8.5); ctx.lineTo(7.0, 6.2)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.appPopupClicked()
        }
    }

    Text {
        x: 15
        y: 48
        width: 235
        height: 28
        text: "Use this application to open all documents like this one."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    // Change All… button (15, 84, 85.5x20)
    Rectangle {
        x: 15
        y: 84
        width: 85.5
        height: 20
        radius: 5
        color: chMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Change All..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: chMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.changeAllClicked()
        }
    }

    Rectangle {
        x: 0
        y: 111.5
        width: 265
        height: 1
        color: root.ruleColor
    }
}

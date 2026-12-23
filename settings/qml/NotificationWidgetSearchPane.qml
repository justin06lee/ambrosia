import QtQuick
import Ambrosia 1.0

// macOS 27.3 NotificationCenter.framework NCWidgetSearchViewController.nib (320x265)
// Widget search controller view with description header, capsule search field, and divider.
Item {
    id: root
    implicitWidth: 320
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string descriptionText: "Description"
    property string placeholderText: "Search"
    property string query: ""

    signal querySubmitted(string text)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textMuted: dark ? "#dad9d9" : "#515151"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9a9999" : "#8a8a8a"
    readonly property color iconColor: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 32
        y: 11
        width: 256
        height: 14
        text: root.descriptionText
        color: root.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // Capsule NSSearchField (outer border x=33..287, y=31..57, r=13)
    Rectangle {
        x: 33
        y: 31
        width: 254
        height: 26
        radius: 13
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: magIcon
            x: 8
            y: 5.5
            width: 15
            height: 15
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.iconColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 4.2, 0, Math.PI * 2)
                ctx.moveTo(9.8, 9.8)
                ctx.lineTo(13.2, 13.2)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { magIcon.requestPaint() }
            }
        }

        Text {
            visible: root.query.length === 0
            x: 25
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholderText
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 25
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextChanged: root.query = text
            onAccepted: root.querySubmitted(root.query)
        }
    }

    // Horizontal hairline separator (x=34, y=67.5, w=286, h=1)
    Rectangle {
        x: 34
        y: 67.5
        width: 286
        height: 1
        color: root.sepColor
    }
}

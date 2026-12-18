// RulerMarkerAccessibilitySheet.qml — Text ruler marker type and value accessibility sheet
// Reference: macOS 26 NSRulerViewAccessibilityPanel-win-531x348 (opaque 349x128)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 349
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight

    property string markerType: "Right Tab Stop"
    property var markerTypes: ["Left Tab Stop", "Right Tab Stop", "Center Tab Stop", "Decimal Tab Stop"]
    property string markerValue: ""

    signal cancelled()
    signal accepted(string markerType, string markerValue)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color popupBg: dark ? "#303030" : "#e3e3e3"
    readonly property color popupText: dark ? "#dfdfdf" : "#232323"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Row 1: Ruler marker type:
    Text {
        x: 20
        y: 25
        text: "Ruler marker type:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        x: 175.5
        y: 20
        width: 153.5
        height: 24
        radius: 6
        color: root.popupBg

        Text {
            x: 13
            width: parent.width - 33
            anchors.verticalCenter: parent.verticalCenter
            text: root.markerType
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
        }

        Canvas {
            id: typeChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { typeChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = root.markerTypes.indexOf(root.markerType)
                root.markerType = root.markerTypes[(idx + 1) % root.markerTypes.length]
            }
        }
    }

    // Row 2: Input ruler marker value:
    Text {
        x: 20
        y: 56
        text: "Input ruler marker value:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelColor
    }

    Rectangle {
        x: 174.5
        y: 51
        width: 155.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.markerValue
            onTextEdited: root.markerValue = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
        }
    }

    // Cancel / OK buttons
    Rectangle {
        x: 185
        y: 84
        width: 66
        height: 24
        radius: 6
        color: root.popupBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 263
        y: 84
        width: 66
        height: 24
        radius: 6
        color: root.popupBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.markerType, root.markerValue)
        }
    }
}

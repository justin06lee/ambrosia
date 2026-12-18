// SmartCardPairSheet — SmartCard user pairing confirmation sheet (macOS 26 BindDialog-win-438x215).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 438
    implicitHeight: 215
    width: 438
    height: 215
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property int identityIndex: 0
    property var identities: [""]
    property string readerName: "Reader Name"
    property string driverName: "Driver Name"

    signal cancelled()
    signal pairRequested(int identityIndex)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color controlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color controlInk: Theme.dark ? "#dfdfdf" : "#232323"

    // Bold 2-line prompt
    Text {
        x: 94
        y: 20
        width: 315
        text: "Do you want to connect the inserted SmartCard with the current user?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Card Identity: [PopUpButton]
    Text {
        x: 94
        y: 72
        width: 84
        height: 16
        text: "Card Identity:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 182
        y: 68
        width: 236
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.identities.length > 0 ? root.identities[root.identityIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        Canvas {
            id: idChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: Theme.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.controlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.identities.length > 1)
                    root.identityIndex = (root.identityIndex + 1) % root.identities.length
            }
        }
    }

    // Reader:
    Text {
        x: 94
        y: 98
        width: 51
        height: 16
        text: "Reader:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 182
        y: 98
        width: 236
        height: 16
        text: root.readerName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Driver:
    Text {
        x: 94
        y: 120
        width: 51
        height: 16
        text: "Driver:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 182
        y: 120
        width: 236
        height: 16
        text: root.driverName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Cancel button
    Rectangle {
        x: 266
        y: 171
        width: 70
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Pair button
    Rectangle {
        x: 348
        y: 171
        width: 70
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Pair"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.pairRequested(root.identityIndex)
        }
    }
}

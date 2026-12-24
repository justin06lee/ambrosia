// SmartCardPairSheet — SmartCard user pairing confirmation sheet (macOS 27.3 ctkbind.app/BindDialog, 438x215).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 438
    implicitHeight: 215
    width: 438
    height: 215
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property int identityIndex: 0
    property var identities: [""]
    property string readerName: "Reader Name"
    property string driverName: "Driver Name"

    signal cancelled()
    signal pairRequested(int identityIndex)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryInk: dark ? "#cfcfcf" : "#444444"
    readonly property color controlFill: dark ? "#303030" : "#e3e3e3"
    readonly property color controlPressedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"

    // Bold 2-line prompt
    Text {
        x: 94
        y: 20
        width: 312
        text: "Do you want to connect the inserted SmartCard with the current user?"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ opsz: 13 })
            color: root.controlInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: idChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 182
        y: 98
        width: 236
        height: 16
        text: root.readerName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 182
        y: 120
        width: 236
        height: 16
        text: root.driverName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Cancel button
    Rectangle {
        x: 266
        y: 171
        width: 70
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.controlPressedFill : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.controlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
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
        color: pairMa.pressed ? root.controlPressedFill : root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Pair"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.controlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: pairMa
            anchors.fill: parent
            onClicked: root.pairRequested(root.identityIndex)
        }
    }
}

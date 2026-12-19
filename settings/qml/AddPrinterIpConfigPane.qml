// macOS 26 Print Center Add IP Printer configuration pane (IP-win-486x350).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 486
    implicitHeight: 350

    property bool isDark: Theme.dark
    property string address: ""
    property var protocols: ["AirPrint", "Internet Printing Protocol - IPP", "Line Printer Daemon - LPD", "HP Jetdirect - Socket"]
    property int protocolIndex: 0
    property string queue: ""
    signal protocolSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 24
        y: 24
        width: 438
        height: 298
        radius: 14
        color: root.isDark ? "#252525" : "#eeeeee"
    }

    Text {
        x: 24
        y: 40.5
        width: 69.5
        text: "Address:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101.5
        y: 35
        width: 345.5
        height: 26
        radius: 6.5
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#393939" : "#cacaca"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.address
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.address = text
        }
    }

    Text {
        x: 102.5
        y: 66
        text: "Enter host name or IP address."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 24
        y: 91.5
        width: 69.5
        text: "Protocol:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 102.5
        y: 87
        width: 343.5
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#dcdcdc"

        Text {
            x: 12
            width: parent.width - 32
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: protoChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#c8c8c8" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.protocolIndex = (root.protocolIndex + 1) % root.protocols.length
                root.protocolSelected(root.protocolIndex)
            }
        }
    }

    Text {
        x: 24
        y: 123.5
        width: 69.5
        text: "Queue:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101.5
        y: 118
        width: 345.5
        height: 26
        radius: 6.5
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#393939" : "#cacaca"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.queue
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.queue = text
        }
    }

    Text {
        x: 102.5
        y: 149
        text: "Leave blank for default queue."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }
}

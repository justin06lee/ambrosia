// macOS 27.3 Golden Gate Print Center Add IP Printer configuration pane (IP-win-486x350).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 486
    implicitHeight: 350

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string address: ""
    property var protocols: ["AirPrint", "Internet Printing Protocol - IPP", "Line Printer Daemon - LPD", "HP Jetdirect - Socket"]
    property int protocolIndex: 0
    property string queue: ""
    property string printerName: ""
    property string printerLocation: ""
    property string driverName: ""
    property bool inspectorEnabled: false
    signal protocolSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 24
        y: 24
        width: 438
        height: 174
        radius: 10
        color: root.isDark ? "#2b2929" : "#f7f7f7"
    }

    Text {
        x: 24
        y: 40.5
        width: 69.5
        text: "Address:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101.5
        y: 35
        width: 345.5
        height: 26
        radius: 7.5
        color: root.isDark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3f3d3d" : "#d2d2d2"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.address
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            onTextEdited: root.address = text
        }
    }

    Text {
        x: 102.5
        y: 66
        text: "Enter host name or IP address."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#e5e5e5" : "#262626"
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
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 102.5
        y: 87
        width: 343.5
        height: 24
        radius: 7
        color: root.isDark ? "#3b3939" : "#e4e4e4"

        Text {
            x: 12
            width: parent.width - 32
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#303030"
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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e5e5e5" : "#303030"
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
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 101.5
        y: 118
        width: 345.5
        height: 26
        radius: 7.5
        color: root.isDark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3f3d3d" : "#d2d2d2"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.queue
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            onTextEdited: root.queue = text
        }
    }

    Text {
        x: 102.5
        y: 149
        text: "Leave blank for default queue."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    // PrinterInspector NSBox card (24, 206, 438x124, r=10)
    Rectangle {
        x: 24
        y: 206
        width: 438
        height: 124
        radius: 10
        color: root.isDark ? "#2b2929" : "#f7f7f7"

        Text {
            x: 16; y: 17; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Name:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
        Rectangle {
            x: 81; y: 12; width: 342; height: 26; radius: 7.5
            color: root.isDark ? "#181818" : "#ffffff"
            border.width: 1; border.color: root.isDark ? "#3f3d3d" : "#d2d2d2"
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerName
                onTextEdited: root.printerName = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.isDark ? "#e5e5e5" : "#262626"; clip: true
            }
        }

        Text {
            x: 16; y: 49; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Location:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
        Rectangle {
            x: 81; y: 44; width: 342; height: 26; radius: 7.5
            color: root.isDark ? "#181818" : "#ffffff"
            border.width: 1; border.color: root.isDark ? "#3f3d3d" : "#d2d2d2"
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerLocation
                onTextEdited: root.printerLocation = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.isDark ? "#e5e5e5" : "#262626"; clip: true
            }
        }

        Text {
            x: 16; y: 79; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Use:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }
        Rectangle {
            x: 83; y: 76; width: 338; height: 24; radius: 7
            color: root.inspectorEnabled
                ? (root.isDark ? "#3b3939" : "#e4e4e4")
                : (root.isDark ? "#333232" : "#ededed")

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root.driverName
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.inspectorEnabled
                    ? (root.isDark ? "#e5e5e5" : "#303030")
                    : (root.isDark ? "#7d7c7c" : "#a8a8a8")
                renderType: Text.QtRendering
            }
            Canvas {
                id: useChevCfg
                x: 319; y: 5; width: 14; height: 14
                property bool darkMode: root.isDark
                property bool en: root.inspectorEnabled
                onDarkModeChanged: requestPaint()
                onEnChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.inspectorEnabled
                        ? (root.isDark ? "#e5e5e5" : "#303030")
                        : (root.isDark ? "#7d7c7c" : "#a8a8a8")
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2)
                    ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8)
                    ctx.stroke()
                }
            }
        }
    }
}

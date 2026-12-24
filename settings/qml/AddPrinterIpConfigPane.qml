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
    property bool showInspector: true
    signal protocolSelected(int index)

    readonly property color bg: root.isDark ? "#1e1e1e" : "#f6f6f6"
    readonly property color cardBg: root.isDark ? "#252525" : "#eeeeee"
    readonly property color ink: root.isDark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.isDark ? "#e0e0e0" : "#242424"
    readonly property color popBg: root.isDark ? "#363636" : "#dcdcdc"
    readonly property color fldBg: root.isDark ? "#171717" : "#ffffff"
    readonly property color fldBdr: root.isDark ? "#393939" : "#cacaca"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 24
        y: 24
        width: 438
        height: root.showInspector ? 174 : 298
        radius: 10
        color: root.cardBg
    }

    Text {
        x: 24
        y: 40.5
        width: 69.5
        text: "Address:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.ink
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 101.5
        y: 35
        width: 345.5
        height: 26
        radius: 6
        color: root.fldBg
        border.width: 1
        border.color: root.fldBdr

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.address
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ink
            renderType: Text.NativeRendering
            onTextEdited: root.address = text
        }
    }

    Text {
        x: 102.5
        y: 66
        text: "Enter host name or IP address."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.ink
        renderType: Text.NativeRendering
    }

    Text {
        x: 24
        y: 91.5
        width: 69.5
        text: "Protocol:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.ink
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 102.5
        y: 87
        width: 343.5
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 12
            width: parent.width - 32
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.protocols[root.protocolIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.ink
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 101.5
        y: 118
        width: 345.5
        height: 26
        radius: 6
        color: root.fldBg
        border.width: 1
        border.color: root.fldBdr

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.queue
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ink
            renderType: Text.NativeRendering
            onTextEdited: root.queue = text
        }
    }

    Text {
        x: 102.5
        y: 149
        text: "Leave blank for default queue."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.ink
        renderType: Text.NativeRendering
    }

    // PrinterInspector NSBox card (24, 206, 438x124, r=10)
    Rectangle {
        visible: root.showInspector
        x: 24
        y: 206
        width: 438
        height: 124
        radius: 10
        color: root.cardBg

        Text {
            x: 16; y: 17; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Name:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.ink
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 81; y: 12; width: 342; height: 26; radius: 6
            color: root.fldBg
            border.width: 1; border.color: root.fldBdr
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerName
                onTextEdited: root.printerName = text
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: root.ink; clip: true; renderType: Text.NativeRendering
            }
        }

        Text {
            x: 16; y: 49; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Location:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.ink
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 81; y: 44; width: 342; height: 26; radius: 6
            color: root.fldBg
            border.width: 1; border.color: root.fldBdr
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.inspectorEnabled
                text: root.printerLocation
                onTextEdited: root.printerLocation = text
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: root.ink; clip: true; renderType: Text.NativeRendering
            }
        }

        Text {
            x: 16; y: 79; width: 60
            horizontalAlignment: Text.AlignRight
            text: "Use:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.ink
            renderType: Text.NativeRendering
        }
        Rectangle {
            x: 83; y: 76; width: 338; height: 24; radius: 6
            color: root.inspectorEnabled
                ? root.popBg
                : (root.isDark ? "#333232" : "#e5e5e5")

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root.driverName
                font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
                color: root.inspectorEnabled
                    ? root.ctrlInk
                    : (root.isDark ? "#7d7c7c" : "#a8a8a8")
                renderType: Text.NativeRendering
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

// NetworkServiceOrderSheet.qml — macOS 27.3 Network Set Service Order sheet
// Nib: Network.appex/ANPServiceOrderSheet.nib (359x299)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 359
    implicitHeight: 299
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string locationName: matchNib ? "Item1" : "Automatic"
    property var services: matchNib ? [] : ["Wi-Fi", "Ethernet", "Thunderbolt Bridge", "USB 10/100/1000 LAN"]
    property int selectedIndex: -1

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

    color: bgColor

    // Location row
    Text {
        x: 44; y: 14; width: 60
        text: "Location:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 108; y: 11.5; width: 205; height: 24; radius: 6
        color: locMa.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.locationName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }

        Canvas {
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.3)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(7.8, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.7)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(7.8, 7.7)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: locMa
            anchors.fill: parent
        }
    }

    // Service Order heading
    Text {
        x: 18; y: 46; width: 91.5
        text: "Service Order:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bordered service list well
    Rectangle {
        x: 20; y: 68; width: 319; height: 156
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.services
            delegate: Rectangle {
                width: ListView.view.width
                height: 24
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelColor
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Instruction label
    Text {
        x: 82.5; y: 232; width: 194.5
        horizontalAlignment: Text.AlignHCenter
        text: "Drag services to change order."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Cancel & OK buttons
    Rectangle {
        x: 187; y: 256; width: 70; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 269; y: 256; width: 70; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

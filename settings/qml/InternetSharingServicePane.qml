// InternetSharingServicePane.qml — macOS 27.3 Sharing Internet Sharing service detail pane
// Nib: Sharing.appex/InternetService.nib (424x287)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string shareFrom: matchNib ? "Item1" : "Ethernet"
    property var targetPorts: []

    signal wifiOptionsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrEdgeColor: dark ? "#222222" : "#fbfbfb"
    readonly property color hdrBottomRule: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrDivColor: dark ? "#424242" : "#e5e5e5"

    color: bgColor

    // Status heading
    Text {
        x: 26; y: 0
        text: "Internet Sharing is On"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Status explanation
    Text {
        x: 6; y: 24; width: 414
        text: "You cannot start Internet sharing because there are no ports available to share your connection. Choose a different connection to share or turn on another port using Network settings"
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    // Share your connection from row
    Text {
        x: 18.5; y: 75; width: 179.5
        horizontalAlignment: Text.AlignRight
        text: "Share your connection from: "
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 202; y: 71; width: 82.5; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.shareFrom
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
            id: popMa
            anchors.fill: parent
        }
    }

    // To computers using label
    Text {
        x: 18.5; y: 113; width: 179.5
        horizontalAlignment: Text.AlignRight
        text: "To computers using:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bordered table with On | Ports header
    Item {
        x: 202; y: 113; width: 217; height: 139

        // Outer table body box
        Rectangle {
            anchors.fill: parent
            color: root.wellFill
            border.width: 1
            border.color: root.wellBorder
        }

        // Banner header covers top+left border (x=0..216, y=0..28)
        Rectangle {
            x: 0; y: 0; width: 216; height: 28
            color: root.wellFill
        }
        // Subtle banner top/left tint matching AppKit NSBannerView
        Rectangle { x: 0; y: 0; width: 216; height: 1; color: root.hdrEdgeColor }
        Rectangle { x: 0; y: 0; width: 1; height: 28; color: root.hdrEdgeColor }
        // Header bottom hairline (1pt + 0.5pt shadow line matching AppKit NSBannerView)
        Rectangle { x: 1; y: 28; width: 215; height: 1; color: root.hdrBottomRule }
        Rectangle { x: 1; y: 29; width: 215; height: 0.5; color: root.dark ? "#2e2e2e" : "#e5e5e5" }

        // Column header titles
        Text {
            x: 1; y: 8; width: 47
            horizontalAlignment: Text.AlignHCenter
            text: "On"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelColor
        }
        Rectangle {
            x: 48; y: 7; width: 1; height: 16
            color: root.hdrDivColor
        }
        Text {
            x: 54; y: 8; width: 130
            text: "Ports"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.labelColor
        }
        Rectangle {
            x: 190; y: 7; width: 1; height: 16
            color: root.hdrDivColor
        }
    }

    // Wi-Fi Options… button
    Rectangle {
        x: 301; y: 262; width: 118; height: 24; radius: 6
        color: wifiMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Wi-Fi Options\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: wifiMa
            anchors.fill: parent
            onClicked: root.wifiOptionsRequested()
        }
    }
}

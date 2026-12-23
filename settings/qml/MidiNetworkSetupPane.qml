// MidiNetworkSetupPane.qml — Audio MIDI Network Setup sessions and live routings pane
// Nib: macOS 27.3 Golden Gate Audio MIDI Setup.app/MIDINetworkDriverInspector.nib (826x458)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 826
    implicitHeight: 458
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string portText: ""
    property string localName: ""
    property string bonjourName: ""
    property string addressText: "Address"
    property int whoConnectIndex: 1
    property int outRoutingIndex: 0
    property int inRoutingIndex: 0
    property bool sessionActive: false

    signal addSession()
    signal removeSession()
    signal addDirectory()
    signal removeDirectory()
    signal connectClicked()
    signal disconnectClicked()
    signal helpClicked()

    readonly property var whoConnectModes: ["No one", "Only computers in my Directory", "Anyone"]
    readonly property var routingDevices: ["-"]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color cardCtrlBg: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardDisBtnBg: dark ? "#333232" : "#ededed"
    readonly property color cardFieldBg: dark ? "#171717" : "#ffffff"
    readonly property color cardFieldBorder: dark ? "#3f3d3d" : "#d2d2d2"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSub: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"
    readonly property color labelBold: dark ? "#e0e0e0" : "#242424"
    readonly property color labelText: dark ? "#e0e0e0" : "#242424"
    readonly property color ctrlText: dark ? "#e0e0e0" : "#242424"
    readonly property color disText: dark ? "#616060" : "#b8b8b8"
    readonly property color glyphInk: dark ? "#9d9d9d" : "#777777"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Left column: My Sessions
    Text {
        x: 20; y: 12
        text: "My Sessions"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: -6; y: 27; width: 445.5; height: 132; radius: 10
        color: root.cardBg

        Rectangle {
            x: 25; y: 17; width: 407.5; height: 77
            color: root.tableBg
            border.width: 1; border.color: root.tableBorder
        }
        // Borderless + and - buttons
        Item {
            x: 25; y: 99.5; width: 23; height: 23
            Rectangle { x: 7; y: 11; width: 9; height: 1; color: root.glyphInk }
            Rectangle { x: 11; y: 7; width: 1; height: 9; color: root.glyphInk }
            MouseArea { anchors.fill: parent; onClicked: root.addSession() }
        }
        Item {
            x: 47; y: 103.5; width: 23; height: 15
            Rectangle { x: 7; y: 7; width: 9; height: 1; color: root.glyphInk }
            MouseArea { anchors.fill: parent; onClicked: root.removeSession() }
        }
    }

    // Left column: Sessions and Directories
    Text {
        x: 20; y: 164
        text: "Sessions and Directories"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: -6; y: 180; width: 445.5; height: 200; radius: 10
        color: root.cardBg

        Rectangle {
            x: 25; y: 15; width: 407.5; height: 142
            color: root.tableBg
            border.width: 1; border.color: root.tableBorder
        }
        Item {
            x: 25; y: 162.5; width: 23; height: 23
            Rectangle { x: 7; y: 11; width: 9; height: 1; color: root.glyphInk }
            Rectangle { x: 11; y: 7; width: 1; height: 9; color: root.glyphInk }
            MouseArea { anchors.fill: parent; onClicked: root.addDirectory() }
        }
        Item {
            x: 47; y: 166.5; width: 23; height: 15
            Rectangle { x: 7; y: 7; width: 9; height: 1; color: root.glyphInk }
            MouseArea { anchors.fill: parent; onClicked: root.removeDirectory() }
        }
        Rectangle {
            x: 338.5; y: 164; width: 94; height: 24; radius: 6
            color: root.cardCtrlBg
            Text {
                anchors.centerIn: parent
                text: "Connect"
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.ctrlText
            }
            MouseArea { anchors.fill: parent; onClicked: root.connectClicked() }
        }
    }

    // Bottom left: Who may connect to me:
    Text {
        x: 19; y: 391
        text: "Who may connect to me:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Item {
        x: 19; y: 414; width: 239; height: 24
        Rectangle { anchors.fill: parent; radius: 6; color: root.winPopupBg }
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.whoConnectModes[root.whoConnectIndex]
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlText
        }
        Canvas {
            id: whoChev
            width: 12; height: 16
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            Connections { target: root; function onDarkChanged() { whoChev.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.whoConnectIndex = (root.whoConnectIndex + 1) % root.whoConnectModes.length
        }
    }

    // Right column: Session
    Text {
        x: 441.5; y: 12
        text: "Session"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 441.5; y: 27; width: 386.5; height: 411; radius: 10
        color: root.cardBg

        // Help button
        Rectangle {
            x: 16; y: 13; width: 24; height: 24; radius: 12
            color: root.cardCtrlBg
            Text {
                anchors.centerIn: parent
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.ctrlText
            }
            MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
        }

        // Port:
        Text {
            x: 228; y: 17; width: 31.5; height: 16
            horizontalAlignment: Text.AlignRight
            text: "Port:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            x: 266.5; y: 12; width: 98; height: 26; radius: 6
            color: root.cardFieldBg
            border.width: 1; border.color: root.cardFieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.sessionActive
                text: root.portText
                onTextEdited: root.portText = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }

        // Local name:
        Text {
            x: 11; y: 49; width: 89.5; height: 16
            horizontalAlignment: Text.AlignRight
            text: "Local name:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            x: 107.5; y: 44; width: 257; height: 26; radius: 6
            color: root.cardFieldBg
            border.width: 1; border.color: root.cardFieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.sessionActive
                text: root.localName
                onTextEdited: root.localName = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }

        // Bonjour name:
        Text {
            x: 11; y: 81; width: 89.5; height: 16
            horizontalAlignment: Text.AlignRight
            text: "Bonjour name:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            x: 107.5; y: 76; width: 257; height: 26; radius: 6
            color: root.cardFieldBg
            border.width: 1; border.color: root.cardFieldBorder
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.sessionActive
                text: root.bonjourName
                onTextEdited: root.bonjourName = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelText; clip: true
            }
        }

        // Participants:
        Text {
            x: 11; y: 126; width: 89.5; height: 16
            horizontalAlignment: Text.AlignRight
            text: "Participants:"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }
        Rectangle {
            x: 108.5; y: 109; width: 255; height: 74
            color: root.tableBg
            border.width: 1; border.color: root.tableBorder
            // Header divider
            Rectangle { x: 1; y: 28; width: 253; height: 1; color: root.headerLine }
            Rectangle { x: 1; y: 29; width: 253; height: 0.5; color: root.headerSub }
            // Column header separator at x = 689 - 441.5 - 108.5 = 139
            Rectangle { x: 139; y: 7; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 11; y: 7
                text: "Name"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.labelText
            }
            Text {
                x: 145; y: 7; width: 104
                text: "Latency adjustm\u2026"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.labelText
                elide: Text.ElideRight
            }
        }

        // Disconnect button (disabled)
        Rectangle {
            x: 271; y: 192; width: 92.5; height: 24; radius: 6
            color: root.sessionActive ? root.cardCtrlBg : root.cardDisBtnBg
            Text {
                anchors.centerIn: parent
                text: "Disconnect"
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.sessionActive ? root.ctrlText : root.disText
            }
            MouseArea { anchors.fill: parent; enabled: root.sessionActive; onClicked: root.disconnectClicked() }
        }

        // Latency: / ms
        Text {
            x: 11; y: 236; width: 48.5; height: 14
            horizontalAlignment: Text.AlignRight
            text: "Latency:"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        Text {
            x: 11; y: 256; width: 46.5; height: 11
            horizontalAlignment: Text.AlignRight
            text: "ms"
            font.family: Theme.uiFont; font.pixelSize: 9
            color: root.labelText
        }

        // Address:
        Text {
            x: 11; y: 286; width: 48.5; height: 14
            horizontalAlignment: Text.AlignRight
            text: "Address:"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        Rectangle {
            x: 70.5; y: 286; width: 294; height: 54
            color: root.tableBg
            border.width: 1; border.color: root.tableBorder
            Text {
                x: 6; y: 2
                text: root.addressText
                font.family: Theme.uiFont; font.pixelSize: 12
                color: root.labelText
            }
        }

        // Live routings
        Text {
            x: 11; y: 358; width: 61.5; height: 32
            horizontalAlignment: Text.AlignRight
            text: "Live\nroutings"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText
        }

        // Outgoing routing popup
        Item {
            x: 80.5; y: 352; width: 241; height: 24
            Rectangle { anchors.fill: parent; radius: 6; color: root.cardCtrlBg }
            Text {
                x: 11; anchors.verticalCenter: parent.verticalCenter
                text: root.routingDevices[root.outRoutingIndex]
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.ctrlText
            }
            Canvas {
                id: outChev
                width: 12; height: 16
                anchors.right: parent.right; anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                Connections { target: root; function onDarkChanged() { outChev.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlText
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                    ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                    ctx.stroke()
                }
            }
        }

        // Incoming routing popup
        Item {
            x: 80.5; y: 380.5; width: 241; height: 24
            Rectangle { anchors.fill: parent; radius: 6; color: root.cardCtrlBg }
            Text {
                x: 11; anchors.verticalCenter: parent.verticalCenter
                text: root.routingDevices[root.inRoutingIndex]
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.ctrlText
            }
            Canvas {
                id: inChev
                width: 12; height: 16
                anchors.right: parent.right; anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                Connections { target: root; function onDarkChanged() { inChev.requestPaint() } }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.ctrlText
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.8, 6.2); ctx.lineTo(6.0, 3.0); ctx.lineTo(9.2, 6.2)
                    ctx.moveTo(2.8, 9.8); ctx.lineTo(6.0, 13.0); ctx.lineTo(9.2, 9.8)
                    ctx.stroke()
                }
            }
        }

        // Routing arrows + network globe glyph
        Canvas {
            id: midiGlobe
            x: 326; y: 356; width: 48; height: 48
            Connections { target: root; function onDarkChanged() { midiGlobe.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.glyphInk
                ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                // Right arrow (->) at top
                ctx.beginPath()
                ctx.moveTo(2.5, 7.5); ctx.lineTo(13.0, 7.5)
                ctx.moveTo(9.0, 3.5); ctx.lineTo(13.0, 7.5); ctx.lineTo(9.0, 11.5)
                ctx.stroke()
                // Left arrow (<-) at bottom
                ctx.beginPath()
                ctx.moveTo(13.0, 36.0); ctx.lineTo(2.5, 36.0)
                ctx.moveTo(6.5, 32.0); ctx.lineTo(2.5, 36.0); ctx.lineTo(6.5, 40.0)
                ctx.stroke()
                // Network globe on right
                const cx = 28.5, cy = 19.5, r = 12.5
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.ellipse(cx - 5.8, cy - r, 11.6, r * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(cx - r, cy); ctx.lineTo(cx + r, cy)
                ctx.moveTo(cx - 10.5, cy - 6.2); ctx.lineTo(cx + 10.5, cy - 6.2)
                ctx.moveTo(cx - 10.5, cy + 6.2); ctx.lineTo(cx + 10.5, cy + 6.2)
                ctx.stroke()
            }
        }
    }
}

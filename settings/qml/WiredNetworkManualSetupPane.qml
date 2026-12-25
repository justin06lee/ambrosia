// macOS 27.3 Golden Gate Setup Assistant Wired Network Manual TCP/IP & DNS pane (WiredNetworkManualSetupView, 671x250).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 671
    implicitHeight: 250

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property var connectionTypes: ["Manually", "Using DHCP", "Using DHCP with manual address", "Using BootP"]
    property int connectionTypeIndex: 0
    property string ipAddress: ""
    property string dhcpClientId: ""
    property string routerAddress: ""
    property string dnsServers: ""
    property string searchDomains: ""
    property string proxyServer: ""
    signal connectionTypeSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    component StatusArrowBadge: Canvas {
        id: badgeCanvas
        width: 17
        height: 17
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.arc(8.5, 8.5, 8.0, 0, Math.PI * 2)
            ctx.fillStyle = root.dark ? "#9c9b9b" : "#7f7f7f"
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#1e1e1e" : "#f6f6f6"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(12.2, 8.5); ctx.lineTo(5.0, 8.5)
            ctx.moveTo(8.3, 5.2); ctx.lineTo(5.0, 8.5); ctx.lineTo(8.3, 11.8)
            ctx.stroke()
        }
    }

    // Left column
    Text {
        x: 20
        y: 20.5
        text: "TCP/IP Connection Type"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 20
        y: 39
        width: 250.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.connectionTypes[root.connectionTypeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            font.letterSpacing: Theme.trackingFor(13)
        }

        Canvas {
            id: connChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.connectionTypeIndex = (root.connectionTypeIndex + 1) % root.connectionTypes.length
                root.connectionTypeSelected(root.connectionTypeIndex)
            }
        }
    }

    Text {
        x: 20
        y: 74
        text: "IP Address"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 19
        y: 92
        width: 224.5
        height: 26
        radius: 6.5
        color: root.dark ? "#1b1b1b" : "#fafafa"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.ipAddress
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextEdited: root.ipAddress = text
        }
    }

    StatusArrowBadge { x: 252; y: 96 }

    Row {
        x: 20
        y: 129.5
        spacing: 3
        Text {
            text: "DHCP Client ID"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            font.letterSpacing: Theme.trackingFor(13)
        }
        Text {
            y: 2
            text: "(optional)"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fafafa" : "#060606"
            font.letterSpacing: Theme.trackingFor(11)
        }
    }

    Rectangle {
        x: 19
        y: 147
        width: 224.5
        height: 26
        radius: 6.5
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#464646" : "#b2b2b2"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.dhcpClientId
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextEdited: root.dhcpClientId = text
        }
    }

    StatusArrowBadge { x: 252; y: 151 }

    Text {
        x: 20
        y: 185
        text: "Router Address"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 19
        y: 205
        width: 224.5
        height: 26
        radius: 6.5
        color: root.dark ? "#1b1b1b" : "#fafafa"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.routerAddress
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextEdited: root.routerAddress = text
        }
    }

    StatusArrowBadge { x: 252; y: 209 }

    // Right column
    Text {
        x: 295.5
        y: 20.5
        text: "DNS Servers"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 294.5
        y: 38
        width: 252.5
        height: 62
        radius: 6.5
        color: root.dark ? "#1b1b1b" : "#fafafa"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.dnsServers
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextChanged: root.dnsServers = text
        }
    }

    Text {
        x: 295.5
        y: 99
        text: "(optional for DHCP & BootP)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }

    Text {
        x: 295.5
        y: 129.5
        text: "Search Domains"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 294.5
        y: 147
        width: 252.5
        height: 26
        radius: 6.5
        color: root.dark ? "#1b1b1b" : "#fafafa"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchDomains
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextEdited: root.searchDomains = text
        }
    }

    Text {
        x: 295.5
        y: 187.5
        text: "Proxy Server"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 294.5
        y: 205
        width: 252.5
        height: 26
        radius: 6.5
        color: root.dark ? "#1b1b1b" : "#fafafa"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.proxyServer
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fafafa" : "#060606"
            onTextEdited: root.proxyServer = text
        }
    }

    Text {
        x: 295.5
        y: 231.5
        text: "Example: proxy.example.com"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(11)
    }
}

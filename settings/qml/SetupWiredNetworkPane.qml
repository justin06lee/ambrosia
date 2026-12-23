import QtQuick
import Ambrosia

// Setup Assistant manual wired TCP/IP & DNS configuration form (macOS 27.3 WiredNetworkManualSetupView, 671x250).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string connectionType: "Manually"
    property string ipAddress: ""
    property string dhcpClientId: ""
    property string routerAddress: ""
    property string dnsServers: ""
    property string searchDomains: ""
    property string proxyServer: ""

    implicitWidth: 671
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color popBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color popInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color dhcpFieldBg: root.matchNib && root.dark ? "#161616" : root.fieldBg
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color dhcpFieldRim: root.matchNib ? (root.dark ? "#4a4848" : "#b8b8b8") : root.fieldRim
    readonly property color badgeBg: root.dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Reusable outer-1pt AppKit field frame
    component FieldBox: Canvas {
        property color fillColor: root.fieldBg
        property color rimColor: root.fieldRim
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 6.5, 6.5)
            ctx.fillStyle = fillColor
            ctx.fill()
            ctx.strokeStyle = rimColor
            ctx.lineWidth = 1.0
            ctx.stroke()
        }
    }

    // Reusable circular left-arrow validation indicator
    component ArrowBadge: Canvas {
        width: 20
        height: 20
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.arc(10, 10, 8.2, 0, Math.PI * 2)
            ctx.fillStyle = root.badgeBg
            ctx.fill()

            ctx.strokeStyle = root.bgColor
            ctx.lineWidth = 1.7
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(14.0, 10.0); ctx.lineTo(6.2, 10.0)
            ctx.moveTo(9.4, 6.8); ctx.lineTo(6.0, 10.0); ctx.lineTo(9.4, 13.2)
            ctx.stroke()
        }
    }

    // Left column labels
    Text { x: 20; y: 20; text: "TCP/IP Connection Type"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    Text { x: 20; y: 73; text: "IP Address"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    Text { x: 20; y: 129; text: "DHCP Client ID"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    Text { x: 112.5; y: 132; text: "(optional)"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 10 }
    Text { x: 20; y: 184; text: "Router Address"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }

    // TCP/IP Connection Type popup (x=20, y=39, w=303, h=24)
    Rectangle {
        x: 20
        y: 39
        width: 303
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.connectionType
            color: root.popInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 12
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4); ctx.lineTo(4.5, 1.8); ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6); ctx.lineTo(4.5, 10.2); ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }
    }

    // Left column fields
    FieldBox {
        x: 19; y: 92; width: 277; height: 26
        TextInput {
            anchors.fill: parent; anchors.margins: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.ipAddress; onTextEdited: root.ipAddress = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    ArrowBadge { x: 303; y: 94.5 }

    FieldBox {
        x: 19; y: 147; width: 277; height: 26
        fillColor: root.dhcpFieldBg
        rimColor: root.dhcpFieldRim
        TextInput {
            anchors.fill: parent; anchors.margins: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.dhcpClientId; onTextEdited: root.dhcpClientId = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    ArrowBadge { x: 303; y: 149.5 }

    FieldBox {
        x: 19; y: 205; width: 277; height: 26
        TextInput {
            anchors.fill: parent; anchors.margins: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.routerAddress; onTextEdited: root.routerAddress = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    ArrowBadge { x: 303; y: 207.5 }

    // Right column labels & fields
    Text { x: 348; y: 20; text: "DNS Servers"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    FieldBox {
        x: 347; y: 38; width: 305; height: 62
        TextEdit {
            anchors.fill: parent; anchors.margins: 6
            text: root.dnsServers; onTextChanged: root.dnsServers = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    Text { x: 348; y: 99; text: "(optional for DHCP & BootP)"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 10 }

    Text { x: 348; y: 129; text: "Search Domains"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    FieldBox {
        x: 347; y: 147; width: 305; height: 26
        TextInput {
            anchors.fill: parent; anchors.margins: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchDomains; onTextEdited: root.searchDomains = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }

    Text { x: 348; y: 187; text: "Proxy Server"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    FieldBox {
        x: 347; y: 205; width: 305; height: 26
        TextInput {
            anchors.fill: parent; anchors.margins: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.proxyServer; onTextEdited: root.proxyServer = text
            color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 13; clip: true
        }
    }
    Text { x: 348; y: 230; text: "Example: proxy.example.com"; color: root.primaryInk; font.family: Theme.uiFont; font.pixelSize: 11 }
}

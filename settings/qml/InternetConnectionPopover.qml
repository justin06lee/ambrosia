// macOS 26 AirPort Utility Internet Connection status popover (AUSmallInternetViewController-view-300x151).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 312
    implicitHeight: 151
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string connectionValue: ""
    property string routerAddress: ""
    property string dnsServers: ""
    property string domainName: ""

    Rectangle {
        x: 0
        y: 0
        width: 312
        height: 151
        color: root.dark ? "#1e1e1e" : "#f6f6f6"

        Text {
            x: 132
            y: 22
            text: "Internet"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        // Right-aligned label column ending at x=123.5
        Text {
            x: 16
            y: 45
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "connection"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d1d1d1" : "#3e3e3e"
            renderType: Text.QtRendering
        }
        Text {
            x: 132
            y: 45
            width: 164
            elide: Text.ElideRight
            text: root.connectionValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Text {
            x: 16
            y: 59
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "router address"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d1d1d1" : "#3e3e3e"
            renderType: Text.QtRendering
        }
        Text {
            x: 132
            y: 59
            width: 164
            elide: Text.ElideRight
            text: root.routerAddress
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Text {
            x: 16
            y: 81
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "DNS servers"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d1d1d1" : "#3e3e3e"
            renderType: Text.QtRendering
        }
        Text {
            x: 132
            y: 81
            width: 164
            wrapMode: Text.Wrap
            text: root.dnsServers
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Text {
            x: 16
            y: 117
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "domain name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d1d1d1" : "#3e3e3e"
            renderType: Text.QtRendering
        }
        Text {
            x: 132
            y: 117
            width: 164
            elide: Text.ElideRight
            text: root.domainName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }
    }
}

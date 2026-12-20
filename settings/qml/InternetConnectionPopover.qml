// macOS 27.3 Golden Gate AirPort Utility Internet Connection status popover (AUSmallInternetViewController-view-300x150).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 150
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
        width: 300
        height: 150
        color: root.dark ? "#242222" : "#ffffff"

        Text {
            x: 127
            y: 22
            text: "Internet"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        // Right-aligned label column ending at x=112
        Text {
            x: 4
            y: 45
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "connection"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d5d5d5" : "#424242"
            renderType: Text.QtRendering
        }
        Text {
            x: 120
            y: 45
            width: 164
            elide: Text.ElideRight
            text: root.connectionValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        Text {
            x: 4
            y: 59
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "router address"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d5d5d5" : "#424242"
            renderType: Text.QtRendering
        }
        Text {
            x: 120
            y: 59
            width: 164
            elide: Text.ElideRight
            text: root.routerAddress
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        Text {
            x: 4
            y: 81
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "DNS servers"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d5d5d5" : "#424242"
            renderType: Text.QtRendering
        }
        Text {
            x: 120
            y: 81
            width: 164
            wrapMode: Text.Wrap
            text: root.dnsServers
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }

        Text {
            x: 4
            y: 117
            width: 108
            horizontalAlignment: Text.AlignRight
            text: "domain name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#d5d5d5" : "#424242"
            renderType: Text.QtRendering
        }
        Text {
            x: 120
            y: 117
            width: 164
            elide: Text.ElideRight
            text: root.domainName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e5e5e5" : "#242424"
            renderType: Text.QtRendering
        }
    }
}

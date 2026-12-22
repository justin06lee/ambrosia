import QtQuick
import Ambrosia

// AirPort connected guest Wi-Fi client IP & signal telemetry popover (macOS 27.3 AUConnectedGuestInfoViewController_IP, 252x158).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string guestName: "guest"
    property string ipAddress: ""
    property string hardwareAddress: ""
    property string quality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    implicitWidth: 252
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color keyInk: root.dark ? "#d4d4d4" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 216
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "guest" : root.guestName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    readonly property var rows: [
        { k: "IP address",       v: root.matchNib ? "" : root.ipAddress,       y: 44 },
        { k: "hardware address", v: root.matchNib ? "" : root.hardwareAddress, y: 60 },
        { k: "quality",          v: root.matchNib ? "" : root.quality,         y: 76 },
        { k: "data rate",        v: root.matchNib ? "" : root.dataRate,        y: 92 },
        { k: "RSSI",             v: root.matchNib ? "" : root.rssi,            y: 108 },
        { k: "PHY mode",         v: root.matchNib ? "" : root.phyMode,         y: 124 }
    ]

    Repeater {
        model: root.rows.length
        delegate: Item {
            width: 252
            height: 14
            y: root.rows[index].y

            Text {
                x: 18
                width: 114
                height: 14
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                text: root.rows[index].k
                color: root.keyInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            Text {
                x: 138
                width: 96
                height: 14
                verticalAlignment: Text.AlignVCenter
                text: root.rows[index].v
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }
        }
    }
}

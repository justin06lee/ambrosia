import QtQuick
import Ambrosia

// AirPort connected guest Wi-Fi client MAC & signal telemetry popover (macOS 27.3 AUConnectedGuestInfoViewController_MAC, 253x142).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string guestName: "guest"
    property string hardwareAddress: ""
    property string quality: ""
    property string dataRate: ""
    property string rssi: ""
    property string phyMode: ""

    implicitWidth: 253
    implicitHeight: 142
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
        width: 217
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "guest" : root.guestName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    readonly property var rows: [
        { k: "hardware address", v: root.matchNib ? "" : root.hardwareAddress, y: 44 },
        { k: "quality",          v: root.matchNib ? "" : root.quality,         y: 60 },
        { k: "data rate",        v: root.matchNib ? "" : root.dataRate,        y: 76 },
        { k: "RSSI",             v: root.matchNib ? "" : root.rssi,            y: 92 },
        { k: "PHY mode",         v: root.matchNib ? "" : root.phyMode,         y: 108 }
    ]

    Repeater {
        model: root.rows.length
        delegate: Item {
            width: 253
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
                width: 97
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

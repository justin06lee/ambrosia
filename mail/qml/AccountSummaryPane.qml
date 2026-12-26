import QtQuick
import Ambrosia

// Account Info summary pane, pixel-matched to macOS 27.3 Mail's
// AccountSummary.nib (512×353 pt).
Rectangle {
    id: pane

    implicitWidth: 512
    implicitHeight: 353
    property bool dark: Theme.dark
    property bool matchNib: false
    property string accountDescription: "<do not localize>"
    property string fullName: "<do not localize>"
    property string emailAddress: "<do not localize>"
    property string userName: "<do not localize>"
    property string incomingServer: "<do not localize>"
    property string incomingSsl: "<do not localize>"
    property string outgoingServer: "<do not localize>"
    property string outgoingSsl: "<do not localize>"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color valueInk: dark ? "#fbfbfb" : "#050505"

    width: implicitWidth
    height: implicitHeight
    color: ground

    readonly property var rows: [
        { label: "Account Description:", value: pane.accountDescription, y: 8 },
        { label: "Full Name:", value: pane.fullName, y: 26 },
        { label: "Email Address:", value: pane.emailAddress, y: 44 },
        { label: "User Name:", value: pane.userName, y: 62 },
        { label: "Incoming Mail Server:", value: pane.incomingServer, y: 98 },
        { label: "SSL:", value: pane.incomingSsl, y: 116 },
        { label: "Outgoing Mail Server:", value: pane.outgoingServer, y: 152 },
        { label: "SSL:", value: pane.outgoingSsl, y: 170 }
    ]

    Repeater {
        model: pane.rows
        Item {
            required property var modelData
            x: 0
            y: modelData.y
            width: pane.width
            height: 16

            Text {
                x: 26
                y: 0.5
                width: 230
                height: 16
                text: modelData.label
                textFormat: Text.PlainText
                color: pane.headingInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                x: 264
                y: 0.5
                width: 230
                height: 16
                text: modelData.value
                textFormat: Text.PlainText
                color: pane.valueInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
    }
}

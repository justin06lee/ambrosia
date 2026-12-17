import QtQuick
import Ambrosia

// Mail Exchange (EWS) Server Settings pane, pixel-matched to macOS 26
// Mail's PreferencesWindow.storyboardc EWSServerSettingsController (362×300 pt).
Rectangle {
    id: root

    implicitWidth: 359.5
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string userName: ""
    property string password: ""
    property bool autoManage: true
    property string internalUrl: ""
    property string externalUrl: ""
    property string outgoingAccount: ""

    signal advancedClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color dividerColor: Theme.dark ? "#393939" : "#dddddd"

    component EwsField: Rectangle {
        property string value: ""
        property bool secret: false
        x: 98; width: 242.5; height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 24
            text: parent.value
            onTextChanged: parent.value = text
            echoMode: parent.secret ? TextInput.Password : TextInput.Normal
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Text { x: 18; y: 24; width: 75; height: 14; text: "User Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    EwsField { y: 19; value: root.userName; onValueChanged: root.userName = value }

    Text { x: 18; y: 54; width: 75; height: 14; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    EwsField { y: 49; secret: true; value: root.password; onValueChanged: root.password = value }

    Item {
        x: 99; y: 80; width: 240.5; height: 14

        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: root.autoManage ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.autoManage
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 20; y: 0; height: 14
            text: "Automatically manage connection settings"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.autoManage = !root.autoManage }
    }

    Text { x: 18; y: 106; width: 75; height: 14; text: "Internal URL:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    EwsField { y: 101; value: root.internalUrl; onValueChanged: root.internalUrl = value }

    Text { x: 18; y: 136; width: 75; height: 14; text: "External URL:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    EwsField { y: 131; value: root.externalUrl; onValueChanged: root.externalUrl = value }

    Rectangle {
        x: 99; y: 162; width: 172.5; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Advanced Exchange Settings"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.advancedClicked() }
    }

    Rectangle { x: 20; y: 189.5; width: 319.5; height: 1; color: root.dividerColor }

    Text { x: 18; y: 202; width: 127; height: 14; text: "Outgoing Mail Account:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 151; y: 199; width: 188.5; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            visible: root.outgoingAccount.length > 0
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: root.outgoingAccount
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 3; width: 11; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 5.2); ctx.lineTo(5.5, 2.5); ctx.lineTo(8.2, 5.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 8.8); ctx.lineTo(5.5, 11.5); ctx.lineTo(8.2, 8.8)
                ctx.stroke()
            }
        }
    }
}

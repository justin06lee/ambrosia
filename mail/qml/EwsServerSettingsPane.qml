import QtQuick
import Ambrosia

// Mail Exchange (EWS) Server Settings pane, pixel-matched to macOS 27.3
// Mail's PreferencesWindow.storyboardc EWSServerSettingsController (360×300 pt).
Rectangle {
    id: root

    implicitWidth: 359.5
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string userName: ""
    property string password: ""
    property bool autoManage: true
    property string internalUrl: ""
    property string externalUrl: ""
    property string outgoingAccount: ""

    signal advancedClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color dividerColor: dark ? "#3f3d3d" : "#e5e5e5"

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
            Accessible.passwordEdit: echoMode === TextInput.Password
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
                    if (!ctx) return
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

    Rectangle { x: 12; y: 189.5; width: 335.5; height: 1; color: root.dividerColor }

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
                if (!ctx) return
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

    Rectangle {
        x: 294; y: 260; width: 45.5; height: 20; radius: 5
        color: saveMa.pressed ? (root.dark ? "#444343" : "#dcdcdc") : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { id: saveMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.saveClicked() }
    }
}

// MailServerSettingsPane.qml — Mail incoming/outgoing IMAP/POP/SMTP server settings pane
// Reference: macOS 27.3 Golden Gate Mail.app PreferencesWindow.storyboardc IMAPPOPServerSettingsController (369x509)
import QtQuick
import QtQuick.Controls
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 369
    implicitHeight: 509
    width: implicitWidth
    height: implicitHeight

    property string protocolName: ""
    property string incomingUserName: ""
    property string incomingPassword: ""
    property string incomingHostName: ""
    property bool incomingAutoManage: true
    property string incomingPort: ""
    property bool incomingUseTLS: true
    property string incomingAuth: ""
    property string extraButtonText: ""

    property string outgoingAccount: ""
    property string outgoingUserName: ""
    property string outgoingPassword: ""
    property string outgoingHostName: ""
    property bool outgoingAutoManage: true
    property string outgoingPort: ""
    property bool outgoingUseTLS: true
    property string outgoingAuth: ""

    signal extraButtonClicked()
    signal saveClicked()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkTextColor: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderColor: dark ? "#a6a5a5" : "#828282"
    readonly property color uncheckedBoxColor: dark ? "#393838" : "#e6e6e6"
    readonly property color checkedBoxColor: dark ? "#434141" : "#dbdbdb"
    readonly property color checkMarkColor: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color popupTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component FieldBox: Rectangle {
        property alias text: input.text
        property string placeholder: ""
        property bool isPassword: false
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0 && placeholder.length > 0
            text: placeholder
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
        }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: isPassword ? TextInput.Password : TextInput.Normal
            Accessible.passwordEdit: echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            clip: true
        }
    }

    component CheckBoxRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14

        Rectangle {
            id: boxRect
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: parent.checked ? root.checkedBoxColor : root.uncheckedBoxColor

            Canvas {
                id: cbCanvas
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkMarkColor
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.2, 7.2)
                    ctx.lineTo(5.8, 10.0)
                    ctx.lineTo(10.8, 4.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { cbCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkTextColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    component PopUpBox: Rectangle {
        property string currentText: ""
        signal clicked()
        height: 20
        radius: 5
        color: root.popupBg

        Text {
            x: 7
            width: parent.width - 24
            anchors.verticalCenter: parent.verticalCenter
            text: parent.currentText
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupTextColor
        }

        Canvas {
            id: popChevron
            x: parent.width - 14.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popupTextColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    // Section 1: Incoming Mail Server (shown when protocolName is set)
    Text {
        visible: root.protocolName.length > 0
        x: 20
        y: 21
        text: "Incoming Mail Server (" + root.protocolName + ")"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 0; width: 99; y: 46
        horizontalAlignment: Text.AlignRight
        text: "User Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 41; width: 242.5
        text: root.incomingUserName
        onTextChanged: root.incomingUserName = text
    }

    Text {
        x: 0; width: 99; y: 76
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 71; width: 242.5
        isPassword: true
        text: root.incomingPassword
        onTextChanged: root.incomingPassword = text
    }

    Text {
        x: 0; width: 99; y: 106
        horizontalAlignment: Text.AlignRight
        text: "Host Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 101; width: 242.5
        text: root.incomingHostName
        onTextChanged: root.incomingHostName = text
    }

    CheckBoxRow {
        x: 108; y: 132; width: 240
        checked: root.incomingAutoManage
        label: "Automatically manage connection settings"
        onToggled: root.incomingAutoManage = !root.incomingAutoManage
    }

    Text {
        x: 0; width: 99; y: 158
        horizontalAlignment: Text.AlignRight
        text: "Port:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 153; width: 148.5
        text: root.incomingPort
        onTextChanged: root.incomingPort = text
    }
    CheckBoxRow {
        x: 262.5; y: 158; width: 86
        checked: root.incomingUseTLS
        label: "Use TLS/SSL"
        onToggled: root.incomingUseTLS = !root.incomingUseTLS
    }

    Text {
        x: 0; width: 99; y: 187
        horizontalAlignment: Text.AlignRight
        text: "Authentication:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    PopUpBox {
        x: 108; y: 184; width: 240.5
        currentText: root.incomingAuth
    }

    Rectangle {
        x: 108; y: 212; width: 30; height: 20
        radius: 5
        color: root.popupBg

        Text {
            anchors.centerIn: parent
            text: root.extraButtonText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupTextColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.extraButtonClicked()
        }
    }

    // Section 2: Outgoing Mail Server (SMTP)
    Text {
        x: 20
        y: 241
        text: "Outgoing Mail Server (SMTP)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 0; width: 99; y: 265
        horizontalAlignment: Text.AlignRight
        text: "Account:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    PopUpBox {
        x: 108; y: 262; width: 240.5
        currentText: root.outgoingAccount
    }

    Rectangle {
        x: 20; y: 289.5; width: 328.5; height: 1
        color: root.sepColor
    }

    Text {
        x: 0; width: 99; y: 303
        horizontalAlignment: Text.AlignRight
        text: "User Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 298; width: 242.5
        text: root.outgoingUserName
        onTextChanged: root.outgoingUserName = text
    }

    Text {
        x: 0; width: 99; y: 333
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 328; width: 242.5
        isPassword: true
        text: root.outgoingPassword
        onTextChanged: root.outgoingPassword = text
    }

    Text {
        x: 0; width: 99; y: 363
        horizontalAlignment: Text.AlignRight
        text: "Host Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 358; width: 242.5
        text: root.outgoingHostName
        onTextChanged: root.outgoingHostName = text
    }

    CheckBoxRow {
        x: 108; y: 389; width: 240
        checked: root.outgoingAutoManage
        label: "Automatically manage connection settings"
        onToggled: root.outgoingAutoManage = !root.outgoingAutoManage
    }

    Text {
        x: 0; width: 99; y: 415
        horizontalAlignment: Text.AlignRight
        text: "Port:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    FieldBox {
        x: 107; y: 410; width: 148.5
        text: root.outgoingPort
        onTextChanged: root.outgoingPort = text
    }
    CheckBoxRow {
        x: 262.5; y: 415; width: 86
        checked: root.outgoingUseTLS
        label: "Use TLS/SSL"
        onToggled: root.outgoingUseTLS = !root.outgoingUseTLS
    }

    Text {
        x: 0; width: 99; y: 444
        horizontalAlignment: Text.AlignRight
        text: "Authentication:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelColor
    }
    PopUpBox {
        x: 108; y: 441; width: 240.5
        currentText: root.outgoingAuth
    }

    // Save button (303, 469, 45.5x20, r: 5)
    Rectangle {
        x: 303; y: 469; width: 45.5; height: 20
        radius: 5
        color: root.popupBg

        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popupTextColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}

import QtQuick
import Ambrosia 1.0

// SecurityAgent new passphrase sheet matched to macOS 27.3
// SecurityAgent.bundle/GenericPassphraseNew.nib (444x255).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: ""
    property string subheading: ""
    property string passwordText: ""
    property string verifyText: ""
    property bool rememberInKeychain: true
    property bool showPassword: true

    signal accepted(string password, bool rememberInKeychain)
    signal cancelled()
    signal helpRequested()

    implicitWidth: 444
    implicitHeight: 255
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color secondaryInk: dark ? "#a8a6a6" : "#666666"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e3e2e2" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        visible: !root.matchNib && root.heading.length > 0
        x: 94
        y: 20
        width: 332
        height: 16
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        elide: Text.ElideRight
    }

    Text {
        visible: !root.matchNib && root.subheading.length > 0
        x: 94
        y: 44
        width: 334
        height: 14
        text: root.subheading
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        elide: Text.ElideRight
    }

    // Password row
    Text {
        x: 94
        y: 70
        width: 66
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 65
        width: 229
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.passwordText
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            Accessible.passwordEdit: echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.passwordText = text
        }
    }

    // Verify row
    Text {
        x: 94
        y: 102
        width: 66
        height: 16
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 97
        width: 229
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.verifyText
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            Accessible.passwordEdit: echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.verifyText = text
        }
    }

    // Checkboxes (in matchNib mode match exact GenericPassphraseNew.nib y=175/183 layout;
    // in interactive Ambrosia mode space cleanly at y=156/180)
    component NibCheckbox: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        width: 258
        height: 16

        Rectangle {
            x: 0
            y: 0.5
            width: 15
            height: 15
            radius: 4
            color: parent.checked ? root.chkOnBg : root.chkOffBg

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color strokeInk: root.chkInk
                onStrokeInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = strokeInk
                    ctx.lineWidth = 1.85
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 8.0)
                    ctx.lineTo(6.4, 10.8)
                    ctx.lineTo(11.3, 4.3)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    NibCheckbox {
        x: 166
        y: root.matchNib ? 175 : 156
        checked: root.rememberInKeychain
        label: "Remember password in my keychain"
        onToggled: root.rememberInKeychain = !root.rememberInKeychain
    }

    NibCheckbox {
        x: 166
        y: root.matchNib ? 183 : 180
        checked: root.showPassword
        label: "Show password"
        onToggled: root.showPassword = !root.showPassword
    }

    // Help button (?)
    Rectangle {
        x: 20
        y: 211
        width: 24
        height: 24
        radius: 12
        color: helpMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Normal
            color: root.btnInk
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }

    // Cancel button
    Rectangle {
        x: 272
        y: 211
        width: 70
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 354
        y: 211
        width: 70
        height: 24
        radius: 6
        color: okMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.passwordText, root.rememberInKeychain)
        }
    }
}

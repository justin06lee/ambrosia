import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headerPrompt: "Enter a new password for your account."
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""

    signal passwordAssistantClicked()
    signal cancelClicked()
    signal setPasswordClicked()

    implicitWidth: 456
    implicitHeight: 229
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color keyInk: root.dark ? "#a5a4a4" : "#6b6b6b"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component ActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            text: parent.label; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    component FieldBox: Rectangle {
        property string value: ""
        property bool secret: false
        signal edited(string v)
        height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                echoMode: parent.parent.secret ? TextInput.Password : TextInput.Normal
                Accessible.passwordEdit: echoMode === TextInput.Password
                text: parent.parent.value; onTextEdited: parent.parent.edited(text)
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 17; y: 20; width: 422; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<< no loc >>" : root.headerPrompt
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }

    Text {
        x: 17; y: 58; width: 97; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "New password:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }
    FieldBox {
        x: 118; y: 55; width: 288; height: 24; secret: true
        value: root.newPassword; onEdited: function(v) { root.newPassword = v }
    }

    // Password Assistant key glyph button (419, 58, 12x18)
    Item {
        x: 413; y: 51.5; width: 23.5; height: 31
        Canvas {
            x: 6; y: 6.5; width: 12; height: 18
            property color ink: root.keyInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                // Key bow ring
                ctx.beginPath(); ctx.arc(6.0, 5.2, 3.6, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.arc(6.0, 4.3, 1.0, 0, Math.PI * 2); ctx.stroke()
                // Key blade + teeth
                ctx.beginPath()
                ctx.moveTo(4.8, 8.8); ctx.lineTo(4.8, 15.2); ctx.lineTo(6.0, 16.5); ctx.lineTo(7.4, 15.0)
                ctx.lineTo(6.6, 13.8); ctx.lineTo(7.6, 12.6); ctx.lineTo(6.8, 11.4); ctx.lineTo(7.2, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.passwordAssistantClicked() }
    }

    Text {
        x: 17; y: 99; width: 97; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Verify:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }
    FieldBox {
        x: 118; y: 97; width: 319; height: 26; secret: true
        value: root.verifyPassword; onEdited: function(v) { root.verifyPassword = v }
    }

    Text {
        x: 17; y: 141; width: 97; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Password hint:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }
    Text {
        x: 18; y: 161; width: 94; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "(Recommended)"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    FieldBox {
        x: 118; y: 141; width: 319; height: 26
        value: root.passwordHint; onEdited: function(v) { root.passwordHint = v }
    }

    ActionBtn { x: 252; y: 186; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    ActionBtn { x: 330; y: 186; width: 106; label: "Set Password"; onClicked: root.setPasswordClicked() }
}

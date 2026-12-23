import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Sign in to the App Store"
    property string messageText: "Enter your account credentials to download and manage apps."
    property string accountId: ""
    property string password: ""

    signal forgotClicked()
    signal helpClicked()
    signal createAccountClicked()
    signal cancelClicked()
    signal signInClicked()

    implicitWidth: 596
    implicitHeight: 195
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color linkText: root.dark ? "#d5d5d5" : "#3a3a3a"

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

    // Original Ambrosia sky-blue folder + curved alias badge (20, 15, 64x64)
    Canvas {
        x: 20; y: 15; width: 64; height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = isDark ? "rgba(0,0,0,0.34)" : "rgba(0,0,0,0.14)"
            ctx.beginPath(); ctx.roundedRect(3, 18, 58, 39, 6, 6); ctx.fill()
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 22)
            tabGrad.addColorStop(0, "#46b8f3"); tabGrad.addColorStop(1, "#33a4e3")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(6, 8); ctx.lineTo(20, 8); ctx.quadraticCurveTo(23, 8, 25, 12)
            ctx.lineTo(56, 12); ctx.quadraticCurveTo(61, 12, 61, 17)
            ctx.lineTo(61, 24); ctx.lineTo(3, 24); ctx.lineTo(3, 12); ctx.quadraticCurveTo(3, 8, 6, 8)
            ctx.closePath(); ctx.fill()
            var frontGrad = ctx.createLinearGradient(0, 16, 0, 56)
            frontGrad.addColorStop(0, "#74d1fc"); frontGrad.addColorStop(1, "#44b3ec")
            ctx.fillStyle = frontGrad
            ctx.beginPath(); ctx.roundedRect(3, 16, 58, 39, 5, 5); ctx.fill()
            ctx.fillStyle = "rgba(255,255,255,0.28)"
            ctx.fillRect(7, 16.5, 50, 1)
            ctx.fillStyle = "rgba(0,0,0,0.18)"
            ctx.beginPath(); ctx.arc(10.5, 55.5, 8.2, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#e6e7e9"
            ctx.beginPath(); ctx.arc(10.5, 54.5, 8.0, 0, Math.PI * 2); ctx.fill()
            ctx.strokeStyle = isDark ? "#333333" : "#b8b9bb"; ctx.lineWidth = 0.7; ctx.stroke()
            ctx.fillStyle = "#181818"
            ctx.beginPath()
            ctx.moveTo(8.0, 59.0)
            ctx.quadraticCurveTo(7.4, 54.5, 11.0, 53.5)
            ctx.lineTo(11.0, 51.4); ctx.lineTo(14.5, 54.2); ctx.lineTo(11.0, 57.0); ctx.lineTo(11.0, 55.0)
            ctx.quadraticCurveTo(9.1, 55.3, 8.8, 59.0)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 97; y: 14; width: 482; height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<Title noloc>" : root.titleText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Text {
        x: 97; y: 36; width: 482; height: 42
        wrapMode: Text.WordWrap
        text: root.matchNib ? "<MESSAGE - NO LOC>\n<MESSAGE - NO LOC>\n<MESSAGE - NO LOC>" : root.messageText
        color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Text {
        x: 97; y: 89; width: 80; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Apple ID"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }
    FieldBox {
        x: 99; y: 108; width: 248; height: 24
        value: root.accountId; onEdited: function(v) { root.accountId = v }
    }

    Text {
        x: 363; y: 89; width: 80; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Password"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
    }
    Text {
        x: 523; y: 89; width: 55; height: 16
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Forgot?"; color: root.linkText
        font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        MouseArea { anchors.fill: parent; onClicked: root.forgotClicked() }
    }
    FieldBox {
        x: 365; y: 108; width: 212; height: 24; secret: true
        value: root.password; onEdited: function(v) { root.password = v }
    }

    Rectangle {
        x: 19; y: 151; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"; color: root.btnText
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }

    ActionBtn { x: 99; y: 151; width: 119.5; label: "Create Apple ID"; onClicked: root.createAccountClicked() }
    ActionBtn { x: 432.5; y: 151; width: 66; label: "Cancel"; onClicked: root.cancelClicked() }
    ActionBtn { x: 510.5; y: 151; width: 65.5; label: "Sign In"; onClicked: root.signInClicked() }
}

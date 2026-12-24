// macOS 27.3 Golden Gate AirPlay password prompt accessory — pixel-matched to
// AirPlayUIAgentPasswordUI-view-244x51 (AirPlayUIAgent.app) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 244
    implicitHeight: 51
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property string password: ""
    property bool rememberPassword: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inputText: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderColor: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color cbLabelColor: dark ? "#e3e3e3" : "#343434"
    readonly property color cbFillChecked: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color cbFillUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color cbTickColor: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered password capsule
    Rectangle {
        x: 18
        y: 0
        width: 208
        height: 18
        radius: 6
        color: "transparent"
        border.width: 1
        border.color: "#000000"

        Text {
            x: 9
            y: 1
            width: 191
            height: 16
            text: "password"
            visible: airplayPass.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: airplayPass
            x: 9
            y: 1
            width: 191
            height: 16
            text: root.password
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.password = text
        }
    }

    // Remember password checkbox (inactive-style neutral checked)
    Item {
        x: 47
        y: 26
        width: 155
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.rememberPassword ? root.cbFillChecked : root.cbFillUnchecked

            Canvas {
                id: rememberCheck
                anchors.fill: parent
                visible: root.rememberPassword
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTickColor
                    ctx.lineWidth = 1.9
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { rememberCheck.requestPaint() }
                    function onRememberPasswordChanged() { rememberCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            width: 130
            height: 16
            text: "Remember password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.rememberPassword = !root.rememberPassword
        }
    }
}

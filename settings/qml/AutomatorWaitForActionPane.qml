import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string messageText: "Perform an action, then click \u201cContinue\u201d to proceed."
    property bool stopAfterEnabled: true
    property string stopAfterMinutes: "1"
    signal messageEdited(string text)
    signal stopAfterToggled(bool value)
    signal minutesEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 10
        text: "Message:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 67.5
        y: 10
        width: 316.5
        height: 56
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"

        TextEdit {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            anchors.topMargin: 2.5
            anchors.bottomMargin: 4
            wrapMode: TextEdit.Wrap
            text: root.messageText
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextChanged: {
                if (text !== root.messageText) {
                    root.messageText = text
                    root.messageEdited(text)
                }
            }
        }
    }

    Item {
        x: 10
        y: 78
        width: 124
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.stopAfterEnabled
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: wfTick
                anchors.fill: parent
                visible: root.stopAfterEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { wfTick.requestPaint() }
                    function onStopAfterEnabledChanged() { wfTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Stop workflow after"
            color: root.dk ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.stopAfterEnabled = !root.stopAfterEnabled
                root.stopAfterToggled(root.stopAfterEnabled)
            }
        }
    }

    Rectangle {
        x: 138
        y: 73
        width: 27
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.stopAfterMinutes
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                root.stopAfterMinutes = text
                root.minutesEdited(text)
            }
        }
    }

    Text {
        x: 172
        y: 78
        text: root.stopAfterMinutes === "1" ? "minute" : "minutes"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }
}

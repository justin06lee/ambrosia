import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string durationText: ""
    property string testToken: "testToRu"
    property bool ignoreAppResponse: false

    implicitWidth: 398
    implicitHeight: 61
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color tokenFill: root.dark ? "#0f3f63" : "#abd8ff"
    readonly property color tokenText: root.dark ? "#dee5ea" : "#171d23"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 20; y: 13; width: 52.5; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Duration:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 75.5; y: 9; width: 93; height: 23; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: root.durationText; onTextEdited: root.durationText = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Text {
        x: 220.5; y: 13; width: 29.5; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Test:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 253; y: 8; width: 93; height: 24; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            Rectangle {
                x: 10; y: 5; width: 73; height: 13; radius: 2.5
                color: root.tokenFill
                Text {
                    anchors.centerIn: parent
                    text: root.testToken
                    color: root.tokenText
                    font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
                }
            }
        }
    }

    Item {
        x: 20; y: 36; width: 175; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.ignoreAppResponse ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.ignoreAppResponse
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: 157; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Ignore Application Response"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.ignoreAppResponse = !root.ignoreAppResponse }
    }
}

// AccessoryConnectionPolicyRow.qml — System Settings card row for Allow accessories to connect policy
// Reference: macOS 27.3 SDTRMConfigPolicyViewController-view-560x62 (opaque 560x60)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 560
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight

    property string labelText: "Allow accessories to connect"
    property string selectedPolicy: ""
    property var policyOptions: ["Ask Every Time", "Ask for New Accessories", "Automatically When Unlocked", "Always"]

    signal policySelected(string policy)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popupBg: dark ? "#424141" : "#e9e9e9"
    readonly property color popupText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 0
        y: 20
        width: 560
        height: 40
        radius: 10
        color: root.cardBg

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.labelText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.textColor
        }

        Rectangle {
            x: 492.5
            y: 8
            width: 57.5
            height: 24
            radius: 6
            color: root.popupBg

            Text {
                x: 8
                width: parent.width - 26
                anchors.verticalCenter: parent.verticalCenter
                text: root.selectedPolicy
                elide: Text.ElideRight
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                color: root.popupText
            }

            Canvas {
                id: policyChevron
                x: parent.width - 17
                y: 6
                width: 10
                height: 12
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.popupText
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
                    function onDarkChanged() { policyChevron.requestPaint() }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    var idx = root.policyOptions.indexOf(root.selectedPolicy)
                    var next = root.policyOptions[(idx + 1) % root.policyOptions.length]
                    root.selectedPolicy = next
                    root.policySelected(next)
                }
            }
        }
    }
}

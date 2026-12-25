import QtQuick
import Ambrosia

// macOS 27.3 VoiceOver Utility — Braille > Displays USB detail inspector (296×265)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string displayTitle: qsTr("ACME Braille Display")
    property bool primaryDisplay: true
    property string statusValue: qsTr("Disconnected")
    property string connectionValue: qsTr("USB")
    property string cellsValue: "40"
    property string statusCellsValue: "0"

    signal assignCommandsClicked()
    signal primaryToggled(bool enabled)

    implicitWidth: 296
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    onDarkChanged: usbPrimaryTick.requestPaint()
    onPrimaryDisplayChanged: usbPrimaryTick.requestPaint()

    // Title
    Text {
        x: 0
        y: 20
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.displayTitle
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Assign Commands... button (74.5, 44, 147×24, r=6)
    Rectangle {
        x: 74.5
        y: 44
        width: 147
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Assign Commands...")
            color: root.dark ? "#e4e4e4" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.assignCommandsClicked()
        }
    }

    // Primary braille display checkbox (81, 88, 14×14)
    Rectangle {
        x: 81
        y: 88
        width: 14
        height: 14
        radius: 4
        color: root.primaryDisplay
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: usbPrimaryTick
            anchors.fill: parent
            visible: root.primaryDisplay
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.65
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(5.9, 9.7)
                ctx.lineTo(10.6, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.primaryDisplay = !root.primaryDisplay
                root.primaryToggled(root.primaryDisplay)
            }
        }
    }

    Text {
        x: 100
        y: 88
        text: qsTr("Primary braille display")
        color: root.dark ? "#e3e3e3" : "#343434"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.primaryDisplay = !root.primaryDisplay
                root.primaryToggled(root.primaryDisplay)
            }
        }
    }

    Repeater {
        model: [
            { k: qsTr("Status:"), v: root.statusValue, y: 110 },
            { k: qsTr("Connection:"), v: root.connectionValue, y: 132 },
            { k: qsTr("Cells:"), v: root.cellsValue, y: 154 },
            { k: qsTr("Status Cells:"), v: root.statusCellsValue, y: 176 }
        ]

        Item {
            required property var modelData
            x: 0
            y: modelData.y
            width: root.width
            height: 20

            Text {
                x: 0
                y: 0.5
                width: 139
                horizontalAlignment: Text.AlignRight
                text: modelData.k
                color: "#7e7e7e"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            Text {
                x: 147.5
                y: 0.5
                text: modelData.v
                color: root.dark ? "#fbfbfb" : "#050505"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }
        }
    }
}

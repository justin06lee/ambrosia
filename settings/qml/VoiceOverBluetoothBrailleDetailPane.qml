import QtQuick
import Ambrosia

// macOS 27.3 VoiceOver Utility — Braille > Displays Bluetooth detail inspector (262×265)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string displayTitle: qsTr("ACME Braille Display")
    property bool primaryDisplay: true
    property string statusValue: qsTr("Disconnected")
    property string connectionValue: qsTr("Bluetooth")
    property string cellsValue: "40"
    property string statusCellsValue: "0"
    property string addressValue: "00-00-00-00-00-00"
    property string nameValue: qsTr("My Bluetooth Braille\nDisplay Name")

    signal assignCommandsClicked()
    signal primaryToggled(bool enabled)

    implicitWidth: 262
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    onDarkChanged: btPrimaryTick.requestPaint()
    onPrimaryDisplayChanged: btPrimaryTick.requestPaint()

    // Title
    Text {
        x: 0
        y: 20
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.displayTitle
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    // Assign Commands... button (57.5, 44, 147×24, r=6)
    Rectangle {
        x: 57.5
        y: 44
        width: 147
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: qsTr("Assign Commands...")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.assignCommandsClicked()
        }
    }

    // Primary braille display checkbox (64, 84, 14×14)
    Rectangle {
        x: 64
        y: 84
        width: 14
        height: 14
        radius: 4
        color: root.primaryDisplay
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: btPrimaryTick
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
        x: 83
        y: 84
        text: qsTr("Primary braille display")
        color: root.dark ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.primaryDisplay = !root.primaryDisplay
                root.primaryToggled(root.primaryDisplay)
            }
        }
    }

    // Key-value metadata rows
    Repeater {
        model: [
            { k: qsTr("Status:"), v: root.statusValue, y: 106 },
            { k: qsTr("Connection:"), v: root.connectionValue, y: 128 },
            { k: qsTr("Cells:"), v: root.cellsValue, y: 150 },
            { k: qsTr("Status Cells:"), v: root.statusCellsValue, y: 172 },
            { k: qsTr("Address:"), v: root.addressValue, y: 194 },
            { k: qsTr("Name:"), v: root.nameValue, y: 216 }
        ]

        Item {
            required property var modelData
            x: 0
            y: modelData.y
            width: root.width
            height: 30

            Text {
                x: 0
                y: 0
                width: 124
                horizontalAlignment: Text.AlignRight
                text: modelData.k
                color: "#7e7e7e"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                renderType: Text.QtRendering
            }

            Text {
                x: 131.5
                y: 0
                width: root.width - 138
                lineHeight: 14
                lineHeightMode: Text.FixedHeight
                text: modelData.v
                color: root.dark ? "#fafafa" : "#060606"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                renderType: Text.QtRendering
            }
        }
    }
}

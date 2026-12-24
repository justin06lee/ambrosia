import QtQuick
import Ambrosia

// macOS 27.3 Bluetooth File Exchange — Incoming Object Push confirmation pane (OBEXAgent/ObjectPushHandler.nib, 388×113)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool acceptAll: false
    property string transferSummary: ""

    signal acceptAllToggled(bool enabled)
    signal declined()
    signal accepted()

    implicitWidth: 388
    implicitHeight: 113
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    // Transfer info card (14, 5, 360×57, r=10)
    Rectangle {
        x: 14
        y: 5
        width: 360
        height: 57
        radius: 10
        color: root.dk ? "#282828" : "#f9f9f9"

        Text {
            anchors.fill: parent
            anchors.margins: 10
            visible: root.transferSummary.length > 0
            text: root.transferSummary
            wrapMode: Text.WordWrap
            color: root.dk ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }
    }

    // Accept all checkbox (12, 83, 14×14)
    Rectangle {
        x: 12
        y: 83
        width: 14
        height: 14
        radius: 4
        color: root.acceptAll
            ? "#017aff"
            : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: acceptAllTick
            anchors.fill: parent
            visible: root.acceptAll
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.6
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
                root.acceptAll = !root.acceptAll
                root.acceptAllToggled(root.acceptAll)
            }
        }
    }

    Text {
        x: 30
        y: 83
        text: qsTr("Accept all")
        color: root.dk ? "#e3e3e3" : "#343434"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.acceptAll = !root.acceptAll
                root.acceptAllToggled(root.acceptAll)
            }
        }
    }

    // Decline button (228, 81, 67×20, r=5)
    Rectangle {
        x: 228
        y: 81
        width: 67
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Decline")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.declined()
        }
    }

    // Accept button (303, 81, 67×20, r=5)
    Rectangle {
        x: 303
        y: 81
        width: 67
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Accept")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

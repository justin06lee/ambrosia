import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 436
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string saveName: ""
    signal canceled()
    signal saved(string name)
    signal recentRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color ink: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"
    readonly property color arrowBg: dk ? "#2c2c2c" : "#e3e3e3"
    readonly property color arrowInk: dk ? "#e0e0e0" : "#242424"
    readonly property color wellBg: dk ? "#252525" : "#eeeeee"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 24
        text: "Save As:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Combobox (79, 19, 338x26, r=6)
    Rectangle {
        x: 79
        y: 19
        width: 338
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8
            y: 4
            width: 298
            height: 18
            verticalAlignment: TextInput.AlignVCenter
            text: root.saveName
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.saveName = text
            onAccepted: root.saved(root.saveName)
        }

        Rectangle {
            x: 309.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.arrowBg

            Canvas {
                id: saveArrow
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.arrowInk
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.0, 7.0)
                    ctx.lineTo(11.75, 10.8)
                    ctx.lineTo(15.5, 7.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.recentRequested()
            }
        }
    }

    // Accessory tray well below combobox (20, 47, 396x10, r=5)
    Rectangle {
        x: 20
        y: 47
        width: 396
        height: 10
        radius: 5
        color: root.wellBg
    }

    // Cancel (272, 72, 66x24)
    Rectangle {
        x: 272; y: 72; width: 66; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.canceled()
        }
    }

    // Save (350, 72, 66x24)
    Rectangle {
        x: 350; y: 72; width: 66; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Save"
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.saved(root.saveName)
        }
    }

    onDkChanged: saveArrow.requestPaint()
}

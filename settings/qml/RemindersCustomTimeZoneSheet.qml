import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string cityText: ""
    property string subtitleText: "DO NOT LOCALIZE"

    signal cancelClicked()
    signal okClicked()

    implicitWidth: 230
    implicitHeight: 154
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnFill: root.dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboChevInk: root.dark ? "#e2e2e2" : "#1f1f1f"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 28; y: 20; width: 184; height: 16
        text: "Type a city name:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // NSComboBox (outer 1pt rim at x=19, y=43, w=192, h=26, r=7)
    Rectangle {
        x: 19; y: 43; width: 192; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8; y: 5; width: 150; height: 16
            text: root.cityText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.cityText = text
        }

        Rectangle {
            x: 163.5; y: 4; width: 23.5; height: 17.5; radius: 4.5
            color: root.comboBtnFill

            Canvas {
                anchors.fill: parent
                property color ink: root.comboChevInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(8.5, 7.2)
                    ctx.lineTo(11.75, 10.4)
                    ctx.lineTo(15.0, 7.2)
                    ctx.stroke()
                }
            }
        }
    }

    Text {
        x: 28; y: 76; width: 184; height: 14
        text: root.subtitleText
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 47; y: 110; width: 62; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 121; y: 110; width: 62; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}

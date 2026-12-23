import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool addGreeting: false
    property string greetingText: ""
    property string exampleValue: "xxx"

    implicitWidth: 432
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color cbOnFill: root.dark ? "#434141" : "#dbdbdb"
    readonly property color cbOffFill: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e2e1e1" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Add Greeting checkbox
    Item {
        x: 10; y: 14; width: 88; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.addGreeting ? root.cbOnFill : root.cbOffFill
            Canvas {
                anchors.fill: parent
                visible: root.addGreeting
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.8, 7.3); ctx.lineTo(6.1, 9.7); ctx.lineTo(10.3, 4.4)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Add Greeting"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.addGreeting = !root.addGreeting }
    }

    // Greeting text field
    Rectangle {
        x: 104.5; y: 9; width: 166; height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 4; width: 154; height: 16
            text: root.greetingText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.greetingText = text
        }
    }

    // Name format popup
    Rectangle {
        x: 277.5; y: 11; width: 144.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "First and Last Name"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 9; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.5); ctx.lineTo(4.5, 2.2); ctx.lineTo(6.8, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.5); ctx.lineTo(4.5, 9.8); ctx.lineTo(6.8, 7.5)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 105.5; y: 40; width: 52; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Example:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
    Text {
        x: 159.5; y: 40; width: 260; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.exampleValue
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }
}

import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string renderDestination: ""
    property string frameTime: ""
    property string frameWidth: ""
    property string frameHeight: ""

    implicitWidth: 400
    implicitHeight: 270
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: root.dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component InputBox: Rectangle {
        property string value: ""
        signal edited(string t)
        radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 4; anchors.rightMargin: 4
                verticalAlignment: Text.AlignVCenter
                text: parent.parent.value
                onTextEdited: parent.parent.edited(text)
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                renderType: Text.NativeRendering; clip: true
            }
        }
    }

    // Render To row
    Text {
        x: 8; y: 8; width: 58.5; height: 14
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
        text: "Render To:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 74.5; y: 5; width: 315.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 10; y: 0; width: parent.width - 24; height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: root.renderDestination
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering; elide: Text.ElideRight
        }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
            width: 8; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 4.4); ctx.lineTo(4.0, 2.0); ctx.lineTo(6.5, 4.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(1.5, 7.6); ctx.lineTo(4.0, 10.0); ctx.lineTo(6.5, 7.6); ctx.stroke()
            }
        }
    }

    // Frame Time row
    Text {
        x: 8; y: 35; width: 162; height: 20
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignTop
        text: "Rendering Frame Time:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 177; y: 34; width: 122; height: 22
        value: root.frameTime
        onEdited: function(t) { root.frameTime = t }
    }
    Text {
        x: 303; y: 38; width: 85; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Seconds"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // Frame Dimensions row
    Text {
        x: 8; y: 63; width: 162; height: 20
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignTop
        text: "Rendering Frame Dimensions:"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 177; y: 62; width: 52; height: 22
        value: root.frameWidth
        onEdited: function(t) { root.frameWidth = t }
    }
    Text {
        x: 231; y: 66; width: 14; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: "x"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    InputBox {
        x: 247; y: 62; width: 52; height: 22
        value: root.frameHeight
        onEdited: function(t) { root.frameHeight = t }
    }
    Text {
        x: 303; y: 66; width: 85; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Pixels"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    // Composition Input Parameters header + rule
    Text {
        x: 10; y: 96; width: 163; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Composition Input Parameters"; color: root.primaryText
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 177; y: 102; width: 213; height: 1
        color: root.ruleColor
    }

    // 5x2 input parameter key/value fields
    Repeater {
        model: 5
        Item {
            required property int index
            InputBox {
                x: 9; y: 122 + index * 30; width: 162; height: 24
            }
            InputBox {
                x: 174; y: 122 + index * 30; width: 217; height: 24
            }
        }
    }
}

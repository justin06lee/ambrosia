import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 410
    implicitHeight: 117
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property var shells: ["", "/bin/zsh", "/bin/bash", "/bin/sh", "/usr/bin/python3"]
    property int shellIndex: 0
    property var inputModes: ["to stdin", "as arguments"]
    property int inputModeIndex: 0
    property string scriptText: ""
    signal scriptEdited(string text)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    component SmallPopup: Rectangle {
        id: sp
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)

        height: 20
        radius: 5
        color: spArea.pressed
               ? (root.dk ? "#454343" : "#dcdcdc")
               : (root.dk ? "#353333" : "#ebebeb")

        Connections {
            target: root
            function onDkChanged() { spChv.requestPaint() }
        }

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: spChv
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.4)
                ctx.lineTo(5.6, 1.8)
                ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6)
                ctx.lineTo(5.6, 10.2)
                ctx.lineTo(8.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: spArea
            anchors.fill: parent
            onClicked: {
                var nxt = (sp.currentIndex + 1) % sp.items.length
                sp.currentIndex = nxt
                sp.picked(nxt)
            }
        }
    }

    Text {
        x: 10
        y: 12
        text: "Shell:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 46; y: 9; width: 144
        items: root.shells
        currentIndex: root.shellIndex
        onPicked: function(i) { root.shellIndex = i }
    }

    Text {
        x: 211
        y: 12
        text: "Pass input:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    SmallPopup {
        x: 276; y: 9; width: 124
        items: root.inputModes
        currentIndex: root.inputModeIndex
        onPicked: function(i) { root.inputModeIndex = i }
    }

    Rectangle {
        x: 10
        y: 36
        width: 390
        height: 71
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 5
            wrapMode: TextEdit.Wrap
            text: root.scriptText
            color: root.dk ? "#ffffff" : "#000000"
            font.family: Theme.monoFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            clip: true
            onTextChanged: {
                if (text !== root.scriptText) {
                    root.scriptText = text
                    root.scriptEdited(text)
                }
            }
        }
    }
}

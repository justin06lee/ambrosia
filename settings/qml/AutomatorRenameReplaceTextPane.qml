// macOS 26 Automator Rename Finder Items Replace Text tab pane — pixel-matched to
// RenameFinderItems main-ReplaceText_t0i4-460x52 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string findText: ""
    property string replaceText: ""
    property var targetScopes: ["full name", "basename only", "extension only"]
    property int scopeIndex: 0
    property bool ignoreCase: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 21.5
        y: 0.5
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 54.5
        y: -5
        width: 153
        height: 24
        radius: 5.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.findText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.findText = text
        }
    }

    Text {
        x: 211.5
        y: 0.5
        text: "in"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 226
        y: -3
        width: 118.5
        height: 20
        radius: 5
        color: scMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.targetScopes[root.scopeIndex] || "full name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: scChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { scChev.requestPaint() } }
        }

        MouseArea {
            id: scMa
            anchors.fill: parent
            onClicked: root.scopeIndex = (root.scopeIndex + 1) % root.targetScopes.length
        }
    }

    Item {
        x: 352.5
        y: 0
        width: 100
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.ignoreCase ? Theme.accent : (root.dk ? "#3d3d3d" : "#ebebeb")
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Ignore Case"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.ignoreCase = !root.ignoreCase
        }
    }

    Text {
        x: 2.5
        y: 32.5
        text: "Replace:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 54.5
        y: 27
        width: 291
        height: 24
        radius: 5.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.replaceText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.replaceText = text
        }
    }
}

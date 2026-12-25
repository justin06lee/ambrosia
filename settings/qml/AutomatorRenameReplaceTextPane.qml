// macOS 27.3 Golden Gate Automator Rename Finder Items Replace Text tab pane — pixel-matched to
// RenameFinderItems main.nib Replace Text tab (460x58) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property string findText: ""
    property string replaceText: ""
    property var targetScopes: ["full name", "basename only", "extension only"]
    property int scopeIndex: 0
    property bool ignoreCase: true

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 21.5
        y: 6.5
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 54.5
        y: 1
        width: 153
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Text {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.findText.length === 0
            text: "this text"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.dk ? "#9e9e9e" : "#777777"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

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
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.findText = text
        }
    }

    Text {
        x: 211.5
        y: 6.5
        text: "in"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 226
        y: 3
        width: 118.5
        height: 20
        radius: 5
        color: scMa.pressed ? (root.dk ? "#454343" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.targetScopes[root.scopeIndex] || "full name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: scChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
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
        y: 6
        width: 100
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.ignoreCase ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: ignTick
                anchors.fill: parent
                visible: root.ignoreCase
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.65; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 10.0); ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { ignTick.requestPaint() }
                    function onIgnoreCaseChanged() { ignTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Ignore Case"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.ignoreCase = !root.ignoreCase
        }
    }

    Text {
        x: 2.5
        y: 38.5
        text: "Replace:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 54.5
        y: 33
        width: 291
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Text {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            visible: root.replaceText.length === 0
            text: "with this text"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.dk ? "#9e9e9e" : "#777777"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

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
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.replaceText = text
        }
    }
}

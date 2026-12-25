// macOS 27.3 Golden Gate Audio Unit AAC Converter Keyboard Shortcuts sheet — pixel-matched to
// CoreAudioAUUI AppleAACConverter-win-349x271 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 349
    implicitHeight: 271
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string monitorSourceKey: "1"
    property string codecKey: "2"
    property string clearClipKey: "delete"
    property string testSourceKey: "S"
    property string testAKey: "A"
    property string testBKey: "B"
    property string chooseAKey: "1"
    property string chooseBKey: "2"

    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // Title
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: "Keyboard Shortcuts"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#808080" : "#8b8b8b"
        renderType: Text.NativeRendering
    }

    // Section 1: Audition and peaks
    Text {
        x: 20
        y: 55.5
        text: "Audition and peaks"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#dfdfdf" : "#232323"
        renderType: Text.NativeRendering
    }

    Text {
        x: 42
        y: 78
        text: "Monitor Source:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 146
        y: 78
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.monitorSourceKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.monitorSourceKey = text
        }
    }

    Text {
        x: 200
        y: 78
        text: "Codec:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 251
        y: 78
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.codecKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.codecKey = text
        }
    }

    Text {
        x: 75
        y: 104
        text: "Clear Clip:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 146
        y: 104
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 2
            anchors.rightMargin: 1
            verticalAlignment: TextInput.AlignVCenter
            text: root.clearClipKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.clearClipKey = text
        }
    }

    // Divider
    Rectangle {
        x: 20
        y: 130.5
        width: 309
        height: 1
        color: root.dk ? "#393939" : "#dddddd"
    }

    // Section 2: Listening Test
    Text {
        x: 20
        y: 139.5
        text: "Listening Test"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#dfdfdf" : "#232323"
        renderType: Text.NativeRendering
    }

    Text {
        x: 92
        y: 167
        text: "Source:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 146
        y: 167
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.testSourceKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.testSourceKey = text
        }
    }

    Text {
        x: 196.5
        y: 167
        text: "A:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 216.5
        y: 167
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.testAKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.testAKey = text
        }
    }

    Text {
        x: 267
        y: 167
        text: "B:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 287
        y: 167
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.testBKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.testBKey = text
        }
    }

    Text {
        x: 76
        y: 191
        text: "Choose A:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 146
        y: 191
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.chooseAKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.chooseAKey = text
        }
    }

    Text {
        x: 196.5
        y: 191
        text: "B:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 216.5
        y: 191
        width: 42
        height: 16
        color: root.dk ? "#484848" : "#ffffff"
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 2
            verticalAlignment: TextInput.AlignVCenter
            text: root.chooseBKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#d2d2d2" : "#666666"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.chooseBKey = text
        }
    }

    // Cancel & OK buttons
    Rectangle {
        x: 177
        y: 227
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 263
        y: 227
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

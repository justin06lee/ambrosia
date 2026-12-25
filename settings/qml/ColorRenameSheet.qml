import QtQuick
import Ambrosia

// AppKit Color Picker Rename Sheet (AppKit.framework/NSColorUserRenameAlert.nib, 248x123).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 248
    implicitHeight: 123
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string promptText: "<prompt>"
    property string colorName: ""

    signal cancelClicked()
    signal renameClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 208
        height: 15
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 19
        y: 42
        width: 210
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 8
            y: 5
            width: parent.width - 16
            height: 16
            text: root.colorName
            onTextEdited: root.colorName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        x: 76
        y: 83
        width: 72
        height: 20
        radius: 5
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 156
        y: 83
        width: 72
        height: 20
        radius: 5
        color: renMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Rename"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: renMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.renameClicked()
        }
    }
}

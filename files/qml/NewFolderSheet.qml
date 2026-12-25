import QtQuick
import Ambrosia

// Finder New Folder prompt sheet (320x182 pt, measured offscreen from
// macOS 27.3 Finder.app NewFolderWindow.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: "New Folder"
    property string parentFolderName: "^0"
    property string folderName: ""
    property string errorText: "Error Message"

    signal accepted(string name)
    signal cancelled()

    implicitWidth: 320
    implicitHeight: 182

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#484747" : "#dcdcdc"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 20.5
            width: 280
            text: root.headingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Text {
            x: 20; y: 46.5
            width: 280
            elide: Text.ElideRight
            text: "Name of new folder inside \u201c" + root.parentFolderName + "\u201d:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        // Folder name text field (19, 69, 282x26, r=7)
        Rectangle {
            x: 19; y: 69
            width: 282; height: 26
            radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.folderName
                onTextEdited: root.folderName = text
                onAccepted: root.accepted(root.folderName)
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                clip: true
            }
        }

        Text {
            visible: root.errorText.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 104.5
            text: root.errorText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 161.5; y: 138; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 235.5; y: 138; width: 64.5; height: 24; radius: 7
            color: createMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Create"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: createMa; anchors.fill: parent; onClicked: root.accepted(root.folderName) }
        }
    }
}

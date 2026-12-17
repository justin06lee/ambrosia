import QtQuick
import Ambrosia

// Finder New Folder prompt sheet (321x138 pt, measured offscreen from
// macOS 26 Finder.app NewFolderWindow.nib).
Item {
    id: root

    property bool dark: false
    property string parentFolderName: "^0"
    property string folderName: ""
    property string errorText: "Error Message"

    signal accepted(string name)
    signal cancelled()

    implicitWidth: 321
    implicitHeight: 138

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: dark ? "#333333" : "#c8c8c8"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Text {
            x: 20; y: 2
            width: 280
            elide: Text.ElideRight
            text: "Name of new folder inside \u201c" + root.parentFolderName + "\u201d:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        // Folder name text field (19, 25, 282x26, r=6)
        Rectangle {
            x: 19; y: 25
            width: 282; height: 26
            radius: 6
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
                renderType: Text.NativeRendering
                clip: true
            }
        }

        Text {
            visible: root.errorText.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 60
            text: root.errorText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 161.5; y: 94; width: 66; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        Rectangle {
            x: 235.5; y: 94; width: 64.5; height: 24; radius: 6
            color: createMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Create"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: createMa; anchors.fill: parent; onClicked: root.accepted(root.folderName) }
        }
    }
}

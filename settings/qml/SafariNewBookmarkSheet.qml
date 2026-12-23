import QtQuick
import Ambrosia

// Safari Add Bookmark sheet (NewBookmark, 330x171).
// Pixel-matched against macOS 27.3 Safari.framework (NewBookmark.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 330
    implicitHeight: 171
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: ""
    property var folders: [" "]
    property int folderIndex: 0
    property string bookmarkName: ""

    signal cancelled()
    signal addClicked(int folderIndex, string bookmarkName)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18
        y: 20
        width: 294
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20
        y: 44
        width: 290
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.folderIndex >= 0 && root.folderIndex < root.folders.length
                  ? root.folders[root.folderIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
            elide: Text.ElideRight
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: if (root.folders.length > 0) root.folderIndex = (root.folderIndex + 1) % root.folders.length
        }
    }

    // NSTextField bezel draws 1pt outside AppKit frame (20, 85, 290x24)
    Rectangle {
        x: 19
        y: 84
        width: 292
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.bookmarkName
            onTextEdited: root.bookmarkName = text
            onAccepted: root.addClicked(root.folderIndex, root.bookmarkName)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 166
        y: 127
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 244
        y: 127
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked(root.folderIndex, root.bookmarkName) }
    }
}

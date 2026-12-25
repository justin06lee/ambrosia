import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Notes.app ICMNoteListCellWithImageAndParticipantsInfoAndFolderView.nib (300x80).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Do not localize"
    property string dateText: "Do not localize"
    property string snippetText: "Do not localize"
    property string participantsText: "Do not localize"
    property string folderText: "Do not localize"
    property url thumbnailSource: ""

    signal activated()

    implicitWidth: 300
    implicitHeight: 80

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"
    readonly property color iconInk: dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 19; y: 8; width: 200; height: 16
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 19; y: 25; width: 86; height: 15
        text: root.dateText
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 110; y: 25; width: 108; height: 15
        text: root.snippetText
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 19; y: 40; width: 199; height: 15
        text: root.participantsText
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    // Outline folder icon (19.5, 58, 15x12)
    Canvas {
        id: folderIcon
        x: 19; y: 57; width: 17; height: 14
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.iconInk;
            ctx.lineWidth = 1.15; ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(1.2, 3.0);
            ctx.quadraticCurveTo(1.2, 1.5, 2.7, 1.5);
            ctx.lineTo(5.8, 1.5);
            ctx.lineTo(7.3, 3.2);
            ctx.lineTo(13.8, 3.2);
            ctx.quadraticCurveTo(15.2, 3.2, 15.2, 4.6);
            ctx.lineTo(15.2, 11.2);
            ctx.quadraticCurveTo(15.2, 12.6, 13.8, 12.6);
            ctx.lineTo(2.7, 12.6);
            ctx.quadraticCurveTo(1.2, 12.6, 1.2, 11.2);
            ctx.closePath();
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(1.4, 5.2); ctx.lineTo(15.0, 5.2);
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { folderIcon.requestPaint(); } }
    }

    Text {
        x: 38; y: 57; width: 180; height: 15
        text: root.folderText
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.secondaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Image {
        visible: root.thumbnailSource.toString().length > 0
        x: 232; y: 7; width: 65; height: 65
        source: root.thumbnailSource
        fillMode: Image.PreserveAspectCrop
        clip: true
    }

    MouseArea { anchors.fill: parent; onClicked: root.activated() }
}

import QtQuick
import Ambrosia

// Finder Shared Folder / Collaboration Banner Bar (ICQBannerView.nib, 335x28).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 335
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string messageText: "Text"
    property string secondaryActionLabel: "Button"
    property string primaryActionLabel: "Button"

    signal secondaryActionClicked()
    signal primaryActionClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#d2d2d2" : "#3a3a3a"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color iconFill: dk ? "#9c9b9b" : "#7f7f7f"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia dual-person collaboration emblem (8, 6, 21x15)
    Canvas {
        x: 8
        y: 6
        width: 21
        height: 15
        property color fillCol: root.iconFill
        property color cutCol: root.bgColor
        onFillColChanged: requestPaint()
        onCutColChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = fillCol;

            // Back-left person head & shoulder
            ctx.beginPath();
            ctx.arc(6.2, 4.8, 2.35, 0, Math.PI * 2);
            ctx.fill();

            ctx.beginPath();
            ctx.moveTo(2.0, 12.2);
            ctx.quadraticCurveTo(2.0, 8.2, 6.2, 8.2);
            ctx.quadraticCurveTo(9.2, 8.2, 9.8, 10.6);
            ctx.lineTo(9.8, 12.2);
            ctx.quadraticCurveTo(9.8, 13.0, 8.8, 13.0);
            ctx.lineTo(3.0, 13.0);
            ctx.quadraticCurveTo(2.0, 13.0, 2.0, 12.2);
            ctx.closePath();
            ctx.fill();

            // Cutout halo separating front person from back person
            ctx.fillStyle = cutCol;
            ctx.beginPath();
            ctx.moveTo(7.4, 13.5);
            ctx.quadraticCurveTo(7.4, 8.0, 13.0, 8.0);
            ctx.quadraticCurveTo(18.6, 8.0, 18.6, 13.5);
            ctx.closePath();
            ctx.fill();

            // Front-right person head & shoulders
            ctx.fillStyle = fillCol;
            ctx.beginPath();
            ctx.arc(13.0, 4.4, 2.7, 0, Math.PI * 2);
            ctx.fill();

            ctx.beginPath();
            ctx.moveTo(8.3, 12.4);
            ctx.quadraticCurveTo(8.3, 8.3, 13.0, 8.3);
            ctx.quadraticCurveTo(17.7, 8.3, 17.7, 12.4);
            ctx.quadraticCurveTo(17.7, 13.2, 16.6, 13.2);
            ctx.lineTo(9.4, 13.2);
            ctx.quadraticCurveTo(8.3, 13.2, 8.3, 12.4);
            ctx.closePath();
            ctx.fill();
        }
    }

    Text {
        x: 37
        y: 6
        width: 166
        height: 15
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 12 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 209
        y: 4
        width: 55
        height: 20
        radius: 5
        color: btn1Ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.secondaryActionLabel
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btn1Ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.secondaryActionClicked()
        }
    }

    Rectangle {
        x: 272
        y: 4
        width: 55
        height: 20
        radius: 5
        color: btn2Ma.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.primaryActionLabel
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btn2Ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.primaryActionClicked()
        }
    }
}

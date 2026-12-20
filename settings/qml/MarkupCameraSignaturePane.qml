// macOS 27.3 Golden Gate Markup Signature Camera capture pane (AnnotationKit).
// Pixel-matched against macOS 27.3 AKSignatureCameraCaptureView.nib (359×394 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 359
    implicitHeight: 394
    width: implicitWidth
    height: implicitHeight

    signal clearRequested()
    signal cancelled()
    signal doneRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"
    readonly property color captionColor: dark ? "#e5e5e5" : "#242424"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Blue camera alignment baseline guide (y=199..201.5, full width)
    Rectangle { x: 0; y: 199.0; width: parent.width; height: 0.5; color: root.dark ? "#10379c" : "#94acff" }
    Rectangle { x: 0; y: 199.5; width: parent.width; height: 1.5; color: root.dark ? "#0e379e" : "#91a9fe" }
    Rectangle { x: 0; y: 201.0; width: parent.width; height: 0.5; color: root.dark ? "#242225" : "#fdfdfe" }

    Text {
        x: 0
        y: 311
        width: root.width
        horizontalAlignment: Text.AlignHCenter
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: "Sign your name on white paper.\nThen hold it to be visible to the camera."
        color: root.captionColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Clear button (x:0 y:370 w:56 h:24)
    Rectangle {
        x: 0
        y: 370
        width: 56
        height: 24
        radius: 6
        color: clearArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Clear"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: clearArea
            anchors.fill: parent
            onClicked: root.clearRequested()
        }
    }

    // Cancel button (x:225 y:370 w:66 h:24)
    Rectangle {
        x: 225
        y: 370
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Done button (x:303 y:370 w:56 h:24)
    Rectangle {
        x: 303
        y: 370
        width: 56
        height: 24
        radius: 6
        color: doneArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: root.doneRequested()
        }
    }
}

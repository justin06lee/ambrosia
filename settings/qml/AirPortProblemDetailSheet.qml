import QtQuick
import Ambrosia

// AirPort Utility Problem More Info Sheet (AUProblemMoreInfoViewController.nib, 500x523).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 500
    implicitHeight: 523
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string okLabel: "OK"
    default property alias contentData: detailHost.data

    signal accepted()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Problem details host container (x=20, y=20, w=460, h=439)
    Item {
        id: detailHost
        x: 20
        y: 20
        width: 460
        height: 439
        clip: true
    }

    Rectangle {
        x: 437.5
        y: 479
        width: 42.5
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.okLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

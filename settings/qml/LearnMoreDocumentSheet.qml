// macOS 27.3 Golden Gate Learn More document scroll sheet — pixel-matched to
// CALearnMoreSheetWindowController-win-648x273 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 648
    implicitHeight: 273
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string documentText: ""

    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered NSScrollView document well (20,20 608x190, 1pt border)
    Rectangle {
        x: 20
        y: 20
        width: 608
        height: 190
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            contentWidth: width
            contentHeight: Math.max(height, docText.implicitHeight + 12)
            boundsBehavior: Flickable.StopAtBounds

            TextEdit {
                id: docText
                x: 6
                y: 6
                width: parent.width - 12
                text: root.documentText
                readOnly: true
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.textColor
                selectByMouse: true
            }
        }
    }

    // OK push button (558,229 70x24, r: 6)
    Rectangle {
        x: 558
        y: 229
        width: 70
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

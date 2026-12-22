import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool locked: true

    signal unlockToggled()
    signal helpRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color boxOuterRim: dark ? "#454343" : "#ececec"
    readonly property color boxMidRim: dark ? "#363434" : "#f4f4f4"
    readonly property color boxFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color helpBg: dark ? "#353333" : "#ebebeb"
    readonly property color helpPressed: dark ? "#444242" : "#dadada"
    readonly property color helpInk: dark ? "#e0e0e0" : "#242424"

    width: 668
    height: 530
    implicitWidth: 668
    implicitHeight: 530

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // TabView rounded box container (20, 34, 628x426, 2-step 0.5pt antialiased rim)
    Rectangle {
        x: 20
        y: 34
        width: 628
        height: 426
        radius: 5
        color: root.boxOuterRim
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 4.5
            color: root.boxMidRim
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 4
                color: root.boxFill
            }
        }
    }

    // Authorization lock prompt (59, 494, 196x16)
    Text {
        x: 59
        y: 494
        text: root.locked ? "Click the lock to make changes." : "Click the lock to prevent further changes."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.locked = !root.locked
                root.unlockToggled()
            }
        }
    }

    // Circular Help button (624, 490, 24x24)
    Rectangle {
        x: 624
        y: 490
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.helpPressed : root.helpBg
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.helpInk
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }
}

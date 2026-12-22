import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Do you want to enable Dictation?"
    property string bodyText: matchNib ? "<< DO NOT LOCALIZE>>  (IntroAlert/IntroText/*)" : "When you enable Dictation, your spoken words are converted to text on your device."

    signal dontAskAgainRequested()
    signal notNowRequested()
    signal okRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    width: 480
    height: 114
    implicitWidth: 480
    implicitHeight: 114

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Bold title (94, 24, 368x16, 13pt Bold)
    Text {
        x: 96
        y: 24
        width: 364
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
    }

    // Body text (94, 48, 368x14, 11pt)
    Text {
        x: 96
        y: 48
        width: 364
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    // Don’t Ask Again button (96, 70, 120.5x24)
    Rectangle {
        x: 96
        y: 70
        width: 120.5
        height: 24
        radius: 6
        color: dontMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Don’t Ask Again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: dontMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dontAskAgainRequested()
        }
    }

    // Not Now button (288, 70, 80x24)
    Rectangle {
        x: 288
        y: 70
        width: 80
        height: 24
        radius: 6
        color: notNowMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: notNowMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.notNowRequested()
        }
    }

    // OK button (380, 70, 80x24)
    Rectangle {
        x: 380
        y: 70
        width: 80
        height: 24
        radius: 6
        color: okMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okRequested()
        }
    }
}

import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 676
    implicitHeight: 432
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string introText: matchNib
        ? "Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize. Placeholder text, no need to localize."
        : "AirPort Utility will guide you through setting up your wireless base station and network configuration."

    signal otherOptionsClicked()
    signal cancelClicked()
    signal nextClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 17
        y: 20
        width: 642
        text: root.introText
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        color: root.primaryText
    }

    Rectangle {
        x: 12
        y: 392
        width: 130
        height: 24
        radius: 6
        color: optMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Other Options"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: optMa
            anchors.fill: parent
            onClicked: root.otherOptionsClicked()
        }
    }

    Rectangle {
        x: 498
        y: 392
        width: 82
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 580
        y: 392
        width: 82
        height: 24
        radius: 6
        color: nextMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Next"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: nextMa
            anchors.fill: parent
            onClicked: root.nextClicked()
        }
    }
}

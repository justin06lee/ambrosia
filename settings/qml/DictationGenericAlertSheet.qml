import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 567
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "<<DO NOT LOCALIZE>>" : "Dictation Alert"
    property string detailText: matchNib ? "<<DO NOT LOCALIZE>>" : "Dictation requires attention before continuing."
    property string secondaryTitle: matchNib ? "<<DO NOT LOCALIZE>>" : "Cancel"
    property string primaryTitle: matchNib ? "<<DO NOT LOCALIZE>>" : "Continue"

    signal secondaryClicked()
    signal primaryClicked()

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
        x: 105
        y: 16
        width: 440
        height: 16
        text: root.headingText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 105
        y: 38
        width: 440
        height: 14
        text: root.detailText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 186
        y: 72
        width: 172
        height: 24
        radius: 6
        color: secMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.secondaryTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: secMa
            anchors.fill: parent
            onClicked: root.secondaryClicked()
        }
    }

    Rectangle {
        x: 375
        y: 72
        width: 172
        height: 24
        radius: 6
        color: priMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.primaryTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: priMa
            anchors.fill: parent
            onClicked: root.primaryClicked()
        }
    }
}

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

    property string headingText: matchNib ? "<<DO NOT LOCALIZE>>" : "Dictation is not available for the current language."
    property string detailText: "You can choose from available languages in Dictation preferences."

    signal dontAskAgainClicked()
    signal notNowClicked()
    signal dictationPrefsClicked()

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
        x: 107
        y: 72
        width: 120.5
        height: 24
        radius: 6
        color: daaMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Don’t Ask Again"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: daaMa
            anchors.fill: parent
            onClicked: root.dontAskAgainClicked()
        }
    }

    Rectangle {
        x: 281.5
        y: 72
        width: 83
        height: 24
        radius: 6
        color: notMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: notMa
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }

    Rectangle {
        x: 381.5
        y: 72
        width: 165.5
        height: 24
        radius: 6
        color: prefMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Dictation Preferences…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: prefMa
            anchors.fill: parent
            onClicked: root.dictationPrefsClicked()
        }
    }
}

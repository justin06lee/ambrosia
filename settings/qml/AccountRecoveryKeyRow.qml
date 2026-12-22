import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/AOSUIAccountContactsRecoveryKeyViewController.nib (480x120).
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleLabel: "Recovery Key:"
    property string statusLabel: "Off"
    property string detailLabel: "Recovery Key Detail Text"
    property string actionLabel: "<DNL>"
    signal actionClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkPlaceholder: dark ? "#d2d2d2" : "#404040"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 16; width: 96; height: 16
        text: root.titleLabel
        color: root.inkPlaceholder
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 116; y: 16; width: 60; height: 16
        text: root.statusLabel
        color: root.inkPlaceholder
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 393.5; y: 12; width: 66.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.actionLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionClicked() }
    }

    Text {
        x: 20; y: 40; width: 440; height: 14
        text: root.detailLabel
        color: root.inkPlaceholder
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 12; y: 118.5; width: 456; height: 1
        color: root.sepColor
    }
}

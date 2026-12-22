import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/AOSUIMsgActionViewController.nib (657x401).
Item {
    id: root
    implicitWidth: 657
    implicitHeight: 401
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "<DNL>No Network Connection"
    property string bodyText: "<DNL>Please check your wifi/network connection."
    property string actionLabel: "<DNL>Open Network Preferences..."
    signal actionClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 38; y: 160.5; width: 581; height: 19
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 16
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 38; y: 191.5; width: 581; height: 16
        text: root.bodyText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 208; y: 219.5; width: 241.5; height: 24; radius: 6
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

    Rectangle {
        x: 613; y: 357; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}

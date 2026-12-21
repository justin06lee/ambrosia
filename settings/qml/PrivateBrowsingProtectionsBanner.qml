// Safari Private Browsing Protections Banner (macOS 27.3 PrivateBrowsingPrivacyProtectionsBanner-view-1477x47)
// 1477x47 pt top-of-page privacy protections notice banner with Dismiss and Reload actions.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 1477
    implicitHeight: 47
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string messageText: "If this page is not displaying as expected, you can reduce advanced privacy protections which may resolve issues."

    signal dismissClicked()
    signal reloadClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnColor: dark ? "#353333" : "#ebebeb"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFgColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 50.5
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        text: root.messageText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    // Dismiss button (x=1157.5, y=11.5, w=71, h=24, r=6)
    Rectangle {
        x: 1157.5; y: 11.5; width: 71; height: 24; radius: 6
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Dismiss"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismissClicked()
        }
    }

    // Reload with Reduced Protections button (x=1236.5, y=11.5, w=224.5, h=24, r=6)
    Rectangle {
        x: 1236.5; y: 11.5; width: 224.5; height: 24; radius: 6
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Reload with Reduced Protections"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.reloadClicked()
        }
    }
}

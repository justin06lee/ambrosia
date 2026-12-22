import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/MMOutOfNetworkSheet.nib (547x397).
Item {
    id: root
    implicitWidth: 547
    implicitHeight: 397
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headerText: "<DNL>Select your email address and we\u2019ll send you a verification link. "
    property string footerText: "If you don\u2019t see your address in the list, contact the person who invited you."
    signal helpClicked()
    signal cancelRequested()
    signal sendVerificationClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20; width: 507; height: 16
        text: root.headerText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 55; width: 507; height: 266
        color: root.rowEven
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Column {
            x: 1; y: 1; width: 505
            Repeater {
                model: 7
                delegate: Rectangle {
                    required property int index
                    width: 505
                    height: index < 6 ? 40 : 24
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    Text {
        x: 20; y: 329; width: 507; height: 16
        text: root.footerText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 353; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 293.5; y: 353; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 371.5; y: 353; width: 155.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Send Verification Link"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sendVerificationClicked() }
    }
}

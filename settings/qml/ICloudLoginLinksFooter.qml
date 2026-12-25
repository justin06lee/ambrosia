// macOS 27.3 iCloud login footer links view (Setup Assistant / iCloudLoginView.nib, 630x170).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 170
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string createAccountLabel: "Create new Apple Account…"
    property string forgotPasswordLabel: "Forgot password?"
    signal createAccountRequested()
    signal forgotPasswordRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0.5
        y: 30
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.createAccountLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        color: root.dark ? "#d1d1d1" : "#3d3d3d"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.createAccountRequested()
        }
    }

    Text {
        x: 1
        y: 56
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.forgotPasswordLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        color: root.dark ? "#d1d1d1" : "#3d3d3d"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotPasswordRequested()
        }
    }
}

import QtQuick
import Ambrosia 1.0

// Accessibility onboarding Flash for Alerts test pane — macOS 27.3 Golden Gate
// UniversalAccess.framework/UAOnboardingFlashForAlertsCustomViewController.nib (450x100).
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 100

    property bool dark: Theme.dark
    property bool matchNib: false
    property string buttonText: qsTr("Test Screen Flash")

    signal testFlashClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#454343" : "#dcdcdc"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        objectName: "a11yFlashTriggerBtn"
        anchors.left: parent.left; anchors.leftMargin: 193
        y: 38
        width: root.matchNib ? 64.5 : Math.max(64.5, btnLabel.implicitWidth + 24)
        height: 24
        radius: 7
        color: btnMa.pressed ? root.btnPress : root.btnBg

        Text {
            id: btnLabel
            anchors.centerIn: parent
            text: root.matchNib ? "Button" : root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.testFlashClicked()
        }
    }
}

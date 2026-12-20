import QtQuick
import Ambrosia

// Kerberos SSO Certificate Picker popover (KerberosCertPickerPopover-view-452x191, 452x191pt).
// Measured against macOS 27.3 Golden Gate AppSSOKerberos KerberosCertPickerPopover in Dark and Light modes.
Item {
    id: root
    implicitWidth: 452
    implicitHeight: 191
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var certificates: []
    property int selectedIndex: -1
    property bool buttonsEnabled: true

    signal selectRequested(int index)
    signal inspectRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color hdrRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#323232" : "#ffffff"
    readonly property color hdrDiv: dark ? "#454545" : "#e5e5e5"
    readonly property color hdrText: dark ? "#e5e5e5" : "#272727"
    readonly property color disBtnFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color disBtnText: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color enBtnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color enBtnText: dark ? "#e5e5e5" : "#303030"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered table well (20, 20, 412x103)
    Rectangle {
        x: 20
        y: 20
        width: 412
        height: 103
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Text {
            x: 11
            y: 7
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Available certificates"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.hdrText
        }
        Rectangle {
            x: 208
            y: 7.5
            width: 1
            height: 15
            color: root.hdrDiv
        }
        Text {
            x: 214.5
            y: 7
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "User Principal Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.hdrText
        }
        Rectangle {
            x: 386
            y: 7.5
            width: 1
            height: 15
            color: root.hdrDiv
        }

        Rectangle {
            x: 1
            y: 28
            width: 410
            height: 1
            color: root.hdrRule
        }
        Rectangle {
            x: 1
            y: 29
            width: 410
            height: 0.5
            color: root.hdrSubRule
            visible: root.dark
        }
    }

    // Select capsule button (20, 143, 66.5x28, r=14)
    Rectangle {
        x: 20
        y: 143
        width: 66.5
        height: 28
        radius: 14
        color: (root.buttonsEnabled || root.selectedIndex >= 0) ? root.enBtnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Select"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: (root.buttonsEnabled || root.selectedIndex >= 0) ? root.enBtnText : root.disBtnText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.buttonsEnabled || root.selectedIndex >= 0
            onClicked: root.selectRequested(root.selectedIndex)
        }
    }

    // Inspect... capsule button (98.5, 143, 84.5x28, r=14)
    Rectangle {
        x: 98.5
        y: 143
        width: 84.5
        height: 28
        radius: 14
        color: (root.buttonsEnabled || root.selectedIndex >= 0) ? root.enBtnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Inspect..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: (root.buttonsEnabled || root.selectedIndex >= 0) ? root.enBtnText : root.disBtnText
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.buttonsEnabled || root.selectedIndex >= 0
            onClicked: root.inspectRequested(root.selectedIndex)
        }
    }
}

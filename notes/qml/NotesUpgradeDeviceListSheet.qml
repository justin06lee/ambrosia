import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Notes.app/ICMStartupDeviceListViewController.nib (786x633).
Item {
    id: root
    implicitWidth: 786
    implicitHeight: 633
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headingText: "Upgrade Notes"
    property string introText: "Do not localize"
    property string warningTitle: "Device can't be upgraded."
    property string footerText: "Upgraded notes may look different.\nNotes on this Mac will also be upgraded. Learn more..."
    property string laterLabel: "Upgrade Later"
    property string upgradeLabel: "Upgrade Now"
    signal upgradeLater()
    signal upgradeNow()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 34; y: 46; width: 718; height: 57
        text: root.headingText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 48
        font.weight: Font.Thin
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 188; y: 136; width: 410; height: 16
        text: root.introText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 183; y: 204; width: 420; height: 234
        radius: root.matchNib ? 0 : 10
        color: root.matchNib ? "#ffaaff" : root.cardFill
    }

    Text {
        x: 18; y: 445; width: 750; height: 17
        text: root.warningTitle
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 10; y: 474; width: 766; height: 40
        text: root.footerText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
    }

    Rectangle {
        x: 263.5; y: 553.5; width: 111.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.laterLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.upgradeLater()
        }
    }

    Rectangle {
        x: 411; y: 553.5; width: 111.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.upgradeLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.upgradeNow()
        }
    }
}

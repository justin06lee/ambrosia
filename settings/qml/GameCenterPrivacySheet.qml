import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDefaultPrivacyViewController_OSX.nib (584x604).
Item {
    id: root
    implicitWidth: 584
    implicitHeight: 604
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Do not localize"
    property string subtitleText: "Do not localize"
    property var options: [
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" },
        { title: "Do not localize", detail: "Do not localize" }
    ]
    property int selectedIndex: -1
    property string secondaryText: ""
    property string continueText: "Continue"
    signal secondaryClicked()
    signal continueClicked()

    readonly property color topBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color footBg: dark ? "#282828" : "#f0f0f0"
    readonly property color footSep: dark ? "#3d3d3d" : "#d8d8d8"
    readonly property color rowSep: dark ? "#4f4f4f" : "#bfbfbf"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color accentFill: dark ? "#0091ff" : "#0088ff"

    // Main top surface (y=0..534)
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 534
        color: root.topBg
    }

    Text {
        x: 60; y: 178; width: 464; height: 28
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 24; font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 60; y: 214; width: 464; height: 16
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Three separated privacy choices (y=260, 326, 392)
    Repeater {
        model: root.options
        Item {
            x: 100; y: 260 + index * 66; width: 384; height: 66

            Rectangle {
                x: 0; y: 0; width: 384; height: 1
                color: root.rowSep
            }

            Text {
                x: 40; y: 17; width: 344; height: 16
                text: modelData.title
                color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                x: 40; y: 34; width: 344; height: 16
                text: modelData.detail
                color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectedIndex = index
            }
        }
    }

    // Footer separator + visual-effect bar (y=534..604)
    Rectangle {
        x: 0; y: 534; width: parent.width; height: 1
        color: root.footSep
    }

    Rectangle {
        x: 0; y: 535; width: parent.width; height: 69
        color: root.footBg

        // Secondary bordered button slot (x=383, y=554 → local y=19, w=74, h=30)
        Rectangle {
            x: 383; y: 19; width: 74; height: 30; radius: 5
            color: "#ffffff"
            border.width: 1
            border.color: "#aaaaaa"
            Text {
                anchors.fill: parent
                visible: root.secondaryText.length > 0
                text: root.secondaryText
                color: "#060606"
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.secondaryClicked() }
        }

        // Primary accent Continue button (x=465, y=554 → local y=19, w=99, h=30)
        Rectangle {
            x: 465; y: 19; width: 99; height: 30; radius: 5
            color: root.accentFill
            Text {
                anchors.fill: parent
                text: root.continueText
                color: "#ffffff"
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueClicked() }
        }
    }
}

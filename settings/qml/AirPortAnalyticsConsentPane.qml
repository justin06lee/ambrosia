// AirPortAnalyticsConsentPane.qml — macOS 27.3 AirPort Utility Assistant Diagnostics & Usage consent pane
// Nib: AirPort Utility.app/AssistantDiagsUsageStatsNSViewController.nib (636x198)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 636
    implicitHeight: 198
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    // -1 matches offscreen unselected NSMatrix; 0 = Send, 1 = Don't send
    property int choice: matchNib ? -1 : 1

    signal learnMoreRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color radioTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e7e7e7" : "#2c2c2c"

    color: bgColor

    Text {
        x: 17; y: 12; width: 602
        text: root.matchNib
              ? "You can help Apple improve its products and user support by having your AirPort base station automatically send Apple information from time to time about how it's working and how you use it."
              : "You can help improve base station products and support by automatically sending diagnostic and usage information from time to time."
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Item {
        x: 179; y: 91.5; width: 437; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.choice === 0 ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: root.choice === 0
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0
            text: root.matchNib ? "Send analytics data to Apple" : "Send analytics data"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.choice = 0
        }
    }

    Item {
        x: 179; y: 114.5; width: 437; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.choice === 1 ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: root.choice === 1
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Don't send"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.choice = 1
        }
    }

    Text {
        x: 137; y: 164; width: 379
        horizontalAlignment: Text.AlignHCenter
        text: root.matchNib ? "<LINK GOES HERE>" : "About Diagnostics & Privacy\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.matchNib ? root.labelColor : Theme.accent.bg
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }
}

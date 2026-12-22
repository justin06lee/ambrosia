import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ConsoleKit.framework/CSKMessageHeaderViewController.nib (534x56).
Item {
    id: root
    implicitWidth: 534
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string processName: "DNT"
    property string subsystem: "DNT"
    property string category: "DNT"
    property string activityId: "DNT"
    property string threadId: "DNT"
    property string pidText: "DNT"
    property string timestampPrimary: "DNT"
    property string timestampSecondary: "DNT"
    property string hideLabel: "Hide"
    signal toggleDetails()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkMuted: dark ? "#d2d2d2" : "#3f3f3f"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 0; width: 534; height: 16
        text: root.processName
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 0; y: 22; width: 61; height: 14
        text: "Subsystem:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 65; y: 22; width: 28; height: 14
        text: root.subsystem
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 96.5; y: 22; width: 52; height: 14
        text: "Category:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 152; y: 22; width: 28; height: 14
        text: root.category
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 183.5; y: 22; width: 29; height: 14
        Text {
            anchors.fill: parent
            text: root.hideLabel
            color: root.inkMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleDetails()
        }
    }

    Text {
        x: 500.5; y: 22; width: 28; height: 14
        text: root.timestampPrimary
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0; y: 42; width: 58; height: 14
        text: "Activity ID:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 61; y: 42; width: 28; height: 14
        text: root.activityId
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 92.5; y: 42; width: 56; height: 14
        text: "Thread ID:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 151.5; y: 42; width: 28; height: 14
        text: root.threadId
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 183; y: 42; width: 22; height: 14
        text: "PID:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 208.5; y: 42; width: 28; height: 14
        text: root.pidText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 510.5; y: 42; width: 24; height: 14
        text: root.timestampSecondary
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}

import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/AOSUICodeEntryViewController.nib (482x246).
Item {
    id: root
    implicitWidth: 482
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Recovery Contact Approval Code"
    property string subtitleText: "Enter the approval code provided by your account recovery contact."
    property string helpLinkText: "Didn\u2019t get the approval code?"
    property string errorText: "CODE ERROR - DNL - Made extra long to see how it wraps in other langauages"
    signal helpClicked()
    signal cancelRequested()
    signal continueRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkMuted: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color inkError: "#ff2600"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 23; y: 14; width: 440; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 23; y: 36; width: 440; height: 14
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 20; y: 127; width: 165; height: 14
        Text {
            anchors.fill: parent
            text: root.helpLinkText
            color: root.inkMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    Text {
        x: 20; y: 149; width: 444; height: 14
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 306.5; y: 202; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 383.5; y: 202; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Continue"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueRequested() }
    }
}

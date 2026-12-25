import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate UnmountAssistantAgent.app/UAAlert.nib (507x145).
Item {
    id: root
    implicitWidth: 507
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: ""
    property string detailText: ""
    property string statusText: "Trying to eject"
    property bool tryingToEject: true
    property string buttonCText: "Button C"
    property string buttonBText: "Button B"
    property string buttonAText: "Button A"
    signal helpClicked()
    signal buttonCClicked()
    signal buttonBClicked()
    signal buttonAClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 92; y: 20; width: 395; height: 16
        visible: root.titleText.length > 0
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 92; y: 44; width: 395; height: 42
        visible: root.detailText.length > 0
        text: root.detailText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    // Button C (left action button)
    Rectangle {
        x: 91; y: 101; width: 77.5; height: 24; radius: 6
        visible: root.matchNib || !root.tryingToEject
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.buttonCText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.buttonCClicked() }
    }

    // Button B
    Rectangle {
        x: 325; y: 101; width: 77; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.buttonBText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.buttonBClicked() }
    }

    // Button A (primary right action)
    Rectangle {
        x: 410; y: 101; width: 77; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.buttonAText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.buttonAClicked() }
    }

    // Help button (x=20, y=102, 24x24)
    Rectangle {
        x: 20; y: 102; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ "opsz": 15 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    // Ejecting status label
    Text {
        x: 76; y: 106; width: 91; height: 16
        visible: root.matchNib || root.tryingToEject
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
}

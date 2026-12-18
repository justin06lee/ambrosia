// RemoteAppleEventsSharingPane.qml — Remote Apple Events sharing access control pane
// Reference: macOS 26 RemoteAEPassword-view-424x286 (opaque 424x282)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 424
    implicitHeight: 282
    width: implicitWidth
    height: implicitHeight

    property string statusHeading: "Screen Sharing is On"
    property string descriptionText: "Remote Apple Events allows applications on other macOS computers to send Apple events to this computer."
    property bool accessControlsEnabled: false
    property int accessMode: 0 // 0 = All users, 1 = Only these users
    property var allowedUsers: []

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color disabledTextColor: dark ? "#565656" : "#b6b6b6"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color radioSelDisabledBg: dark ? "#2e2e2e" : "#e4e4e4"
    readonly property color radioUnselDisabledBg: dark ? "#292929" : "#eaeaea"
    readonly property color radioDisabledDot: dark ? "#7f7f7f" : "#9a9a9a"
    readonly property color radioSelBg: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioUnselBg: dark ? "#343434" : "#dedede"
    readonly property color radioDot: dark ? "#e1e1e1" : "#202020"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#353535" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 28
        y: 1
        text: root.statusHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Text {
        x: 8
        y: 24
        width: 408
        wrapMode: Text.WordWrap
        lineHeight: 1.12
        text: root.descriptionText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    Rectangle {
        x: 5
        y: 93.5
        width: 413
        height: 1
        color: root.sepColor
    }

    Text {
        x: 7
        y: 111
        text: "Allow access for:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Radio 1: All users
    Rectangle {
        x: 115
        y: 112
        width: 15
        height: 15
        radius: 7.5
        color: !root.accessControlsEnabled
               ? (root.accessMode === 0 ? root.radioSelDisabledBg : root.radioUnselDisabledBg)
               : (root.accessMode === 0 ? root.radioSelBg : root.radioUnselBg)

        Rectangle {
            visible: root.accessMode === 0
            width: 5
            height: 5
            radius: 2.5
            anchors.centerIn: parent
            color: root.accessControlsEnabled ? root.radioDot : root.radioDisabledDot
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.accessControlsEnabled
            onClicked: root.accessMode = 0
        }
    }

    Text {
        x: 136
        y: 111
        text: "All users"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.accessControlsEnabled ? root.textColor : root.disabledTextColor
    }

    // Radio 2: Only these users:
    Rectangle {
        x: 115
        y: 130
        width: 15
        height: 15
        radius: 7.5
        color: !root.accessControlsEnabled
               ? (root.accessMode === 1 ? root.radioSelDisabledBg : root.radioUnselDisabledBg)
               : (root.accessMode === 1 ? root.radioSelBg : root.radioUnselBg)

        Rectangle {
            visible: root.accessMode === 1
            width: 5
            height: 5
            radius: 2.5
            anchors.centerIn: parent
            color: root.accessControlsEnabled ? root.radioDot : root.radioDisabledDot
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.accessControlsEnabled
            onClicked: root.accessMode = 1
        }
    }

    Text {
        x: 136
        y: 129
        text: "Only these users:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.accessControlsEnabled ? root.textColor : root.disabledTextColor
    }

    // Allowed users list box
    Rectangle {
        x: 136.5
        y: 150
        width: 281.5
        height: 102
        color: root.listBg
        border.width: 1
        border.color: root.listBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.allowedUsers
            delegate: Text {
                required property string modelData
                width: ListView.view.width
                height: 22
                leftPadding: 8
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.textColor
            }
        }
    }
}

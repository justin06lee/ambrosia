// RemoteAppleEventsSharingPane.qml — Remote Apple Events sharing access control pane
// Reference: macOS 27.3 Sharing.appex/RemoteAEPassword.nib (424x282)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 424
    implicitHeight: 282
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusHeading: "Screen Sharing is On"
    property string descriptionText: "Remote Apple Events allows applications on other macOS computers to send Apple events to this computer."
    property bool accessControlsEnabled: true
    property int accessMode: 0 // 0 = All users, 1 = Only these users
    property var allowedUsers: []

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color radioTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledTextColor: dark ? "#6d6d6d" : "#b6b6b6"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color radioSelDisabledBg: dark ? "#343232" : "#eeeeee"
    readonly property color radioUnselDisabledBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color radioDisabledDot: dark ? "#858585" : "#9a9a9a"
    readonly property color radioSelBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioUnselBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color listBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color listBorder: dark ? "#3a3a3a" : "#e8e8e8"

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
        x: 114.5
        y: 110
        width: 16
        height: 16
        radius: 8
        color: !root.accessControlsEnabled
               ? (root.accessMode === 0 ? root.radioSelDisabledBg : root.radioUnselDisabledBg)
               : (root.accessMode === 0 ? root.radioSelBg : root.radioUnselBg)

        Rectangle {
            visible: root.accessMode === 0
            width: 6
            height: 6
            radius: 3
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
        color: root.accessControlsEnabled ? root.radioTextColor : root.disabledTextColor
    }

    // Radio 2: Only these users:
    Rectangle {
        x: 114.5
        y: 128
        width: 16
        height: 16
        radius: 8
        color: !root.accessControlsEnabled
               ? (root.accessMode === 1 ? root.radioSelDisabledBg : root.radioUnselDisabledBg)
               : (root.accessMode === 1 ? root.radioSelBg : root.radioUnselBg)

        Rectangle {
            visible: root.accessMode === 1
            width: 6
            height: 6
            radius: 3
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
        color: root.accessControlsEnabled ? root.radioTextColor : root.disabledTextColor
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

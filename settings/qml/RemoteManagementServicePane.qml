// RemoteManagementServicePane.qml — macOS 27.3 Sharing Remote Management / ARD service detail pane
// Nib: Sharing.appex/ARDService.nib (424x287)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string statusTitle: matchNib ? "Screen Sharing is On" : "Remote Management is On"
    property string statusSubtitle: matchNib ? "Multiline Label" : "Other users can manage this computer using Remote Desktop."
    property bool allUsersAllowed: true
    property var allowedUsers: []

    signal computerSettingsRequested()
    signal optionsRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color radioTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color radioOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

    color: bgColor

    // Status heading
    Text {
        x: 26; y: 0
        text: root.statusTitle
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Status description
    Text {
        x: 6; y: 24; width: 415
        text: root.statusSubtitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    // Computer Settings… button
    Rectangle {
        x: 270.5; y: 60; width: 148.5; height: 24; radius: 6
        color: csMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Computer Settings\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: csMa
            anchors.fill: parent
            onClicked: root.computerSettingsRequested()
        }
    }

    // Horizontal rule
    Rectangle {
        x: 6; y: 95.5; width: 412; height: 1
        color: root.ruleColor
    }

    // Allow access for label + radios
    Text {
        x: 5; y: 112
        text: "Allow access for:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Item {
        x: 114.5; y: 112; width: 128; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: root.allUsersAllowed ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: root.allUsersAllowed
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0
            text: "All users"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.allUsersAllowed = true
        }
    }

    Item {
        x: 114.5; y: 130; width: 128; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: !root.allUsersAllowed ? root.radioOnFill : root.radioOffFill
            Rectangle {
                visible: !root.allUsersAllowed
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Only these users:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.radioTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.allUsersAllowed = false
        }
    }

    // Users list well
    Rectangle {
        x: 136.5; y: 152; width: 281.5; height: 102
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.allowedUsers
            delegate: Text {
                x: 8; height: 22
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
            }
        }
    }

    // Options… button
    Rectangle {
        x: 336; y: 262; width: 82; height: 24; radius: 6
        color: optMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Options\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: optMa
            anchors.fill: parent
            onClicked: root.optionsRequested()
        }
    }
}

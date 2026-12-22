import QtQuick
import Ambrosia 1.0

// Configuration profile installation details sheet matched to macOS 27.3
// ConfigurationProfilesUI.bundle/SimpleInstallDetails.nib (490x358).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "Install Configuration Profile?"
    property string subtitle: "Review the profile details below before continuing."
    property string secondaryLabel: "Cancel"
    property string primaryLabel: "Install…"

    default property alias detailsContent: detailsContainer.data

    signal cancelled()
    signal accepted()

    implicitWidth: 490
    implicitHeight: 358
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20
        y: 20
        width: 450
        height: 16
        text: root.matchNib ? "<DoNotLoc> Multiline Label" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }

    Text {
        x: 20
        y: 44
        width: 450
        height: 14
        text: root.matchNib ? "<DoNotLoc> Multiline Label" : root.subtitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
    }

    Item {
        id: detailsContainer
        x: 20
        y: 66
        width: 450
        height: 219
        clip: true
    }

    Rectangle {
        x: 0
        y: 292.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }

    Rectangle {
        x: 256
        y: 314
        width: 101
        height: 24
        radius: 6
        color: secMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "<DoNotLoc>" : root.secondaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: secMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 369
        y: 314
        width: 101
        height: 24
        radius: 6
        color: priMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.matchNib ? "<DoNotLoc>" : root.primaryLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: priMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}

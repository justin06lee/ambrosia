import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate InternetAccounts.framework/AppSelectionPanel.nib (417x347).
Item {
    id: root
    implicitWidth: 417
    implicitHeight: 347
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string promptText: matchNib ? "<<>>" : "Select the apps you want to use with this account:"
    property string cancelText: "Cancel"
    property string doneText: "Done"
    property var appItems: [
        { name: "Mail", enabled: true },
        { name: "Contacts", enabled: true },
        { name: "Calendars", enabled: true },
        { name: "Notes", enabled: true }
    ]
    signal helpClicked()
    signal cancelClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkBg: dark ? "#434141" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18; y: 60; width: 381; height: 16
        text: root.promptText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Column {
        x: 95; y: 84; width: 286; height: 210
        spacing: 10
        visible: !root.matchNib

        Repeater {
            model: root.appItems
            Row {
                spacing: 8
                height: 22
                Rectangle {
                    width: 16; height: 16; radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.checkBg
                }
                Text {
                    text: modelData.name
                    color: root.inkPrimary
                    font.family: Theme.uiFont; font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    Rectangle {
        x: 20; y: 302; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 225; y: 303; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.cancelText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 317; y: 303; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.doneText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}

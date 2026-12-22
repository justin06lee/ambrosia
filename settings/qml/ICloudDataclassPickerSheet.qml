// ICloudDataclassPickerSheet.qml — macOS 27.3 iCloud Account Dataclass Selection sheet
// Nib: iCloudSwiftUIPlugin.bundle/iCloudAccountDataclassSelection.nib (438x402)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 438
    implicitHeight: 402
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string accountAddress: matchNib ? "<<>>" : "user@example.com"
    property var dataclasses: matchNib ? [] : ["iCloud Drive", "Photos", "Mail", "Contacts", "Calendars", "Reminders", "Notes"]

    signal cancelled()
    signal addAccountClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 18; y: 57; width: 63
        horizontalAlignment: Text.AlignRight
        text: "Account:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 85; y: 57; width: 335
        elide: Text.ElideRight
        text: root.accountAddress
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 18; y: 85; width: 63
        horizontalAlignment: Text.AlignRight
        text: "Use with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    ListView {
        x: 87; y: 85; width: 331; height: 254
        clip: true
        model: root.dataclasses
        delegate: Text {
            height: 24
            verticalAlignment: Text.AlignVCenter
            text: modelData
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }
    }

    Rectangle {
        x: 238; y: 359; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 316; y: 359; width: 102; height: 24; radius: 6
        color: addMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Add Account"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: addMa
            anchors.fill: parent
            onClicked: root.addAccountClicked()
        }
    }
}

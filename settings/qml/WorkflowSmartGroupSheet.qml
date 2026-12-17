import QtQuick
import Ambrosia

// Workflow Smart Group editor sheet, pixel-matched to macOS 26
// Automator.framework AMSmartGroups.nib (545×400 pt).
Rectangle {
    id: root

    implicitWidth: 545
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string groupName: ""
    property bool matchRule: false
    property bool limitItems: false
    property string sortBy: "most recently added"

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"
    readonly property color placeholderInk: Theme.dark ? "#7a7a7a" : "#8b8b8b"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color chkOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color disChk: Theme.dark ? "#292929" : "#e9e9e9"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 20; y: 20; width: 40; height: 15
        text: "Name:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 63.5; y: 14; width: 462.5; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text {
            visible: root.groupName.length === 0
            x: 6; anchors.verticalCenter: parent.verticalCenter
            text: "No Selection"; color: root.placeholderInk; font.family: Theme.uiFont; font.pixelSize: 13
        }
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.groupName; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.groupName = text
        }
    }

    // Match the following rule
    Item {
        x: 20; y: 55; width: 180; height: 16
        Rectangle { x: 0; y: 0; width: 16; height: 16; radius: 4.5; color: root.chkOff }
        Text { x: 22; y: 0; height: 16; text: "Match the following rule:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    }

    // Limit number of items to (disabled) + disabled field + Sort by + popup
    Item {
        x: 20; y: 328; width: 180; height: 16
        Rectangle { x: 0; y: 0; width: 16; height: 16; radius: 4.5; color: root.disChk }
        Text { x: 22; y: 0; height: 16; text: "Limit number of items to:"; color: root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    }
    Rectangle {
        x: 200.5; y: 323; width: 82; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        clip: true
        Text { x: 6; anchors.verticalCenter: parent.verticalCenter; text: "No Selectio"; color: root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    }
    Text {
        x: 301; y: 328; width: 48; height: 16
        text: "Sort by"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 353; y: 324; width: 172; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.sortBy; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Rectangle {
        x: 381; y: 356; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 459; y: 356; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}

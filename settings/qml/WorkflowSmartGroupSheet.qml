import QtQuick
import Ambrosia

// Workflow Smart Group editor sheet, pixel-matched to macOS 27.3
// Automator.framework AMSmartGroups.nib (545×400 pt).
Rectangle {
    id: root

    implicitWidth: 545
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string groupName: ""
    property bool matchRule: true
    property bool limitItems: true
    property string limitCount: ""
    property string sortBy: "most recently added"

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color chkTextInk: dark ? "#dedddd" : "#272727"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20; y: 20; width: 40; height: 15
        text: "Name:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 63.5; y: 14; width: 462.5; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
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
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.matchRule ? root.chkOn : root.chkOff
            Canvas {
                visible: root.matchRule; anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Match the following rule:"; color: root.chkTextInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.matchRule = !root.matchRule }
    }

    // Limit number of items to + field + Sort by + popup
    Item {
        x: 20; y: 328; width: 180; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.limitItems ? root.chkOn : root.chkOff
            Canvas {
                visible: root.limitItems; anchors.fill: parent
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph.toString(); ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Limit number of items to:"; color: root.chkTextInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.limitItems = !root.limitItems }
    }
    Rectangle {
        x: 200.5; y: 323; width: 82; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        clip: true
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.limitCount; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.limitCount = text
        }
    }
    Text {
        x: 301; y: 328; width: 48; height: 16
        text: "Sort by"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 353; y: 324; width: 172; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.sortBy; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.ctrlInk.toString(); ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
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

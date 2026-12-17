import QtQuick
import Ambrosia

// Keychain Access Control pane, pixel-matched to macOS 26
// Keychain Access.app ACLEditor.nib (488×294 pt).
Rectangle {
    id: root

    implicitWidth: 488
    implicitHeight: 294
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool allowAll: true
    property bool askPassword: false
    property string displayLabel: ""
    property string statusText: ""
    property bool canSave: false

    signal addAppClicked()
    signal removeAppClicked()
    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledInk: Theme.dark ? "#767676" : "#9c9c9c"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color tableFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color pmFill: Theme.dark ? "#383838" : "#ebebeb"
    readonly property color pmBorder: Theme.dark ? "#565656" : "#afafaf"

    // Radio 1: Allow all applications
    Item {
        x: 18; y: 17; width: 240; height: 14
        Rectangle {
            width: 14; height: 14; radius: 7
            color: root.allowAll ? root.checkOnFill : root.checkOffFill
            Rectangle { visible: root.allowAll; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.checkOnTick }
        }
        Text { x: 19; y: 0; height: 14; text: "Allow all applications to access this item"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allowAll = true }
    }

    // Radio 2: Confirm before allowing access
    Item {
        x: 18; y: 33; width: 240; height: 14
        Rectangle {
            width: 14; height: 14; radius: 7
            color: !root.allowAll ? root.checkOnFill : root.checkOffFill
            Rectangle { visible: !root.allowAll; anchors.centerIn: parent; width: 5; height: 5; radius: 2.5; color: root.checkOnTick }
        }
        Text { x: 19; y: 0; height: 14; text: "Confirm before allowing access"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.allowAll = false }
    }

    // Indented checkbox: Ask for Keychain password
    Item {
        x: 36; y: 54; width: 175; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.askPassword ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.askPassword
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Ask for Keychain password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.askPassword = !root.askPassword }
    }

    Text { x: 335.5; y: 20; width: 133.5; height: 30; text: root.statusText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; wrapMode: Text.WordWrap }

    Text { x: 273; y: 62; width: 72; height: 14; text: "Display label:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 351; y: 57; width: 118; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 7; y: 0; width: parent.width - 14; height: 24; text: root.displayLabel; onTextChanged: root.displayLabel = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter }
    }

    Text { x: 19; y: 85; width: 250; height: 14; text: "Always allow access by these applications:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    // Applications table
    Rectangle {
        x: 20; y: 103; width: 448; height: 139
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Text { x: 11; y: 8; height: 14; text: "Name"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrLine }
        Rectangle { visible: Theme.dark; x: 1; y: 29; width: parent.width - 2; height: 0.5; color: "#2e2e2e" }
    }

    // + / - square buttons
    Rectangle {
        x: 20; y: 254; width: 24; height: 20
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#363636" : "#e3e3e3" }
            GradientStop { position: 1.0; color: Theme.dark ? "#404040" : "#f7f7f7" }
        }
        border.width: 1; border.color: root.pmBorder
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(12, 5.5); ctx.lineTo(12, 14.5); ctx.moveTo(7.5, 10); ctx.lineTo(16.5, 10); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addAppClicked() }
    }
    Rectangle {
        x: 43; y: 254; width: 24; height: 20
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#363636" : "#e3e3e3" }
            GradientStop { position: 1.0; color: Theme.dark ? "#404040" : "#f7f7f7" }
        }
        border.width: 1; border.color: root.pmBorder
        Canvas {
            anchors.fill: parent
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = ink; ctx.lineWidth = 1.4
                ctx.beginPath(); ctx.moveTo(7.5, 10); ctx.lineTo(16.5, 10); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeAppClicked() }
    }

    Rectangle {
        x: 373.5; y: 254; width: 94.5; height: 20; radius: 5
        color: root.canSave ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Save Changes"; color: root.canSave ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canSave; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.saveClicked() }
    }
}

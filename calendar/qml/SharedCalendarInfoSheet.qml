import QtQuick
import Ambrosia

// Shared CalDAV Calendar Get Info sheet (525x252 pt, measured offscreen
// from macOS 27.3 Calendar.app CalDAVSharedToMeCalendarInspector.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string headingText: "<<do not localize>>"
    property string calendarName: ""
    property string sharedByText: "John Doe <DO NOT LOCALIZE>"
    property string calendarDescription: ""
    property bool ignoreAlerts: true
    property bool affectsAvailability: true
    property bool activeControls: false

    signal accountInfoRequested()
    signal accepted(string name, string description, bool ignoreAlerts, bool affectsAvailability)
    signal cancelled()

    implicitWidth: 525
    implicitHeight: 252

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color defaultBg: activeControls ? "#017aff" : btnBg
    readonly property color defaultPressed: activeControls ? "#0066d6" : btnPressed
    readonly property color defaultInk: activeControls ? "#ffffff" : ink
    readonly property color chkOn: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#424141" : "#dbdbdb")
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    component CheckBoxRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 240
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: cb.checked ? root.chkOn : root.chkOff
            Canvas {
                visible: cb.checked; anchors.fill: parent
                property color g: root.chkGlyph
                onGChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0; text: cb.label; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 20; y: 20; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                var g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        Text {
            x: 92; y: 20; text: root.headingText; color: root.headingInk
            font.family: Theme.uiFont; font.pixelSize: 14; font.weight: 700; renderType: Text.NativeRendering
        }

        Text {
            x: 90; y: 49; width: 102; horizontalAlignment: Text.AlignRight
            text: "Name:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 44; width: 254; height: 26; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.calendarName; onTextEdited: root.calendarName = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering; clip: true
            }
        }

        Rectangle {
            x: 464; y: 45; width: 41; height: 24; radius: 7; color: root.btnBg
            Canvas {
                x: 24; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.4; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(1.5, 4.2); c.lineTo(4.5, 1.4); c.lineTo(7.5, 4.2);
                    c.moveTo(1.5, 7.8); c.lineTo(4.5, 10.6); c.lineTo(7.5, 7.8);
                    c.stroke();
                }
            }
        }

        Text {
            x: 90; y: 77; width: 102; horizontalAlignment: Text.AlignRight
            text: "Shared by:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }
        Text {
            x: 200; y: 77; width: 305; elide: Text.ElideRight
            text: root.sharedByText; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }

        Text {
            x: 90; y: 101; width: 102; horizontalAlignment: Text.AlignRight
            text: "Description:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 100; width: 307; height: 59; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextEdit {
                anchors.fill: parent; anchors.margins: 6
                text: root.calendarDescription
                onTextChanged: if (text !== root.calendarDescription) root.calendarDescription = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                wrapMode: TextEdit.Wrap; renderType: Text.NativeRendering; clip: true
            }
        }

        CheckBoxRow {
            x: 200; y: 166
            checked: root.ignoreAlerts; label: "Ignore alerts"
            onToggled: root.ignoreAlerts = !root.ignoreAlerts
        }
        CheckBoxRow {
            x: 200; y: 188
            checked: root.affectsAvailability; label: "Events affect availability"
            onToggled: root.affectsAvailability = !root.affectsAvailability
        }

        Rectangle {
            x: 20; y: 208; width: 120; height: 24; radius: 7
            color: acctMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Account Info…"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: acctMa; anchors.fill: parent; onClicked: root.accountInfoRequested() }
        }
        Rectangle {
            x: 349; y: 208; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }
        Rectangle {
            x: 433; y: 208; width: 72; height: 24; radius: 7
            color: okMa.pressed ? root.defaultPressed : root.defaultBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.defaultInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.activeControls ? 500 : 400; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.calendarName, root.calendarDescription, root.ignoreAlerts, root.affectsAvailability) }
        }
    }
}

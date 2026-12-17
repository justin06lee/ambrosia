import QtQuick
import Ambrosia

// Exchange Calendar Get Info sheet (526x312 pt, measured offscreen from
// macOS 26 Calendar.app ExchangeCalendarInspector.nib).
Item {
    id: root

    property bool dark: false
    property string headingText: "<<do not localize>>"
    property string calendarName: ""
    property string calendarDescription: ""
    property bool ignoreAlerts: true
    property bool affectsAvailability: true
    property bool activeControls: false

    signal accountInfoRequested()
    signal accepted(string name, string description, bool ignoreAlerts)
    signal cancelled()

    implicitWidth: 526
    implicitHeight: 312

    readonly property color ground: dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: dark ? "#ffffff" : "#000000"
    readonly property color ink: dark ? "#dfdfdf" : "#212121"
    readonly property color disInk: dark ? "#626262" : "#a2a2a2"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: dark ? "#333333" : "#c8c8c8"
    readonly property color divider: dark ? "#393939" : "#d4d4d4"
    readonly property color btnBg: dark ? "#303030" : "#dadada"
    readonly property color btnPressed: dark ? "#404040" : "#c8c8c8"
    readonly property color chkOn: activeControls ? (dark ? "#067eff" : "#0078f9") : (dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color chkOff: dark ? "#343434" : "#d5d5d5"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e1e1e1" : "#1f1f1f")
    readonly property color chkDisOn: dark ? "#2e2e2e" : "#dbdbdb"
    readonly property color chkDisGlyph: dark ? "#626262" : "#a2a2a2"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 20; y: 18; width: 64; height: 64
            onPaint: {
                var c = getContext("2d"); c.clearRect(0, 0, width, height);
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
            x: 92; y: 18; text: root.headingText; color: root.headingInk
            font.family: Theme.uiFont; font.pixelSize: 14; font.weight: 700; renderType: Text.NativeRendering
        }

        Text {
            x: 90; y: 47; width: 102; horizontalAlignment: Text.AlignRight
            text: "Name:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 42; width: 253; height: 26; radius: 6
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
            x: 465; y: 43; width: 41; height: 24; radius: 6; color: root.btnBg
            Canvas {
                x: 24; y: 6; width: 9; height: 12
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); c.clearRect(0, 0, width, height);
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
            text: "Description:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 76; width: 308; height: 63; radius: 6
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextEdit {
                anchors.fill: parent; anchors.margins: 6
                text: root.calendarDescription
                onTextChanged: if (text !== root.calendarDescription) root.calendarDescription = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
                wrapMode: TextEdit.Wrap; renderType: Text.NativeRendering; clip: true
            }
        }

        // Ignore alerts (enabled checkbox)
        Item {
            x: 200; y: 145; width: 180; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.ignoreAlerts ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.ignoreAlerts; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0; text: "Ignore alerts"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.ignoreAlerts = !root.ignoreAlerts }
        }

        // Events affect availability (disabled checkbox)
        Item {
            x: 200; y: 165; width: 220; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4
                color: root.chkDisOn
                Canvas {
                    visible: root.affectsAvailability; anchors.fill: parent
                    property color g: root.chkDisGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0; text: "Events affect availability"; color: root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
        }

        // Separator (100, 197.5, 398x1)
        Rectangle {
            x: 100; y: 197.5; width: 398; height: 1
            color: root.divider
        }

        // Exchange availability note
        Text {
            x: 100; y: 202; width: 378
            wrapMode: Text.WordWrap
            text: "The events in this calendar won't affect availability and won't reflect updated invitations and invitee responses. You can only use these features in your main Exchange calendar."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 20; y: 268; width: 120; height: 24; radius: 6
            color: acctMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Account Info…"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: acctMa; anchors.fill: parent; onClicked: root.accountInfoRequested() }
        }
        Rectangle {
            x: 350; y: 268; width: 72; height: 24; radius: 6
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "Cancel"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }
        Rectangle {
            x: 434; y: 268; width: 72; height: 24; radius: 6
            color: okMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; text: "OK"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.calendarName, root.calendarDescription, root.ignoreAlerts) }
        }
    }
}

import QtQuick
import Ambrosia

// Exchange Calendar Get Info sheet (526x312 pt, measured offscreen from
// macOS 27.3 Calendar.app ExchangeCalendarInspector.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "<<do not localize>>"
    property string calendarName: ""
    property string calendarDescription: ""
    property bool ignoreAlerts: true
    property bool affectsAvailability: true
    property bool activeControls: true

    signal accountInfoRequested()
    signal accepted(string name, string description, bool ignoreAlerts)
    signal cancelled()

    implicitWidth: 526
    implicitHeight: 312

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color divider: dark ? "#474646" : "#eaeaea"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color chkOn: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color chkDisOn: dark ? "#343232" : "#ececec"
    readonly property color chkDisGlyph: dark ? "#6d6d6d" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.ground

        Canvas {
            x: 20; y: 18; width: 64; height: 64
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
            x: 92; y: 18; text: root.headingText; color: root.headingInk
            font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold; font.variableAxes: ({ "opsz": 14 }); renderType: Text.NativeRendering
        }

        Text {
            x: 90; y: 47.5; width: 102; horizontalAlignment: Text.AlignRight
            text: "Name:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 42; width: 253; height: 26; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextInput {
                anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.calendarName; onTextEdited: root.calendarName = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering; clip: true
            }
        }

        Rectangle {
            x: 465; y: 43; width: 41; height: 24; radius: 7; color: root.btnBg
            Canvas {
                x: parent.width - 20; y: 4.5; width: 12; height: 15
                property color s: root.btnInk; onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0);
                    c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4);
                    c.stroke();
                }
            }
        }

        Text {
            x: 90; y: 77.5; width: 102; horizontalAlignment: Text.AlignRight
            text: "Description:"; color: root.ink
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        }

        Rectangle {
            x: 199; y: 76; width: 308; height: 63; radius: 7
            color: root.fieldBg; border.width: 1; border.color: root.fieldRim
            TextEdit {
                anchors.fill: parent; anchors.margins: 6
                text: root.calendarDescription
                onTextChanged: if (text !== root.calendarDescription) root.calendarDescription = text
                color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 })
                wrapMode: TextEdit.Wrap; renderType: Text.NativeRendering; clip: true
            }
        }

        // Ignore alerts (enabled checkbox)
        Item {
            x: 200; y: 145; width: 180; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.ignoreAlerts ? root.chkOn : root.chkOff
                Canvas {
                    visible: root.ignoreAlerts; anchors.fill: parent
                    property color g: root.chkGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0.5; text: "Ignore alerts"; color: root.chkInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { anchors.fill: parent; onClicked: root.ignoreAlerts = !root.ignoreAlerts }
        }

        // Events affect availability (disabled checkbox)
        Item {
            x: 200; y: 165; width: 220; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: root.chkDisOn
                Canvas {
                    visible: root.affectsAvailability; anchors.fill: parent
                    property color g: root.chkDisGlyph; onGChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                        c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                    }
                }
            }
            Text { x: 22; y: 0.5; text: "Events affect availability"; color: root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        }

        // Separator (100, 197.5, 398x1)
        Rectangle {
            x: 100; y: 197.5; width: 398; height: 1
            color: root.divider
        }

        // Exchange availability note
        Text {
            x: 100; y: 200.5; width: 396
            wrapMode: Text.WordWrap
            text: "The events in this calendar won't affect availability and won't reflect updated invitations and invitee responses. You can only use these features in your main Exchange calendar."
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 16
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 20; y: 268; width: 120; height: 24; radius: 7
            color: acctMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: root.matchNib ? "Account Info..." : "Account Info…"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: acctMa; anchors.fill: parent; onClicked: root.accountInfoRequested() }
        }
        Rectangle {
            x: 350; y: 268; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }
        Rectangle {
            x: 434; y: 268; width: 72; height: 24; radius: 7
            color: okMa.pressed ? root.accentPressed : (root.activeControls ? root.accentBlue : root.btnBg)
            Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "OK"; color: root.activeControls ? "#ffffff" : root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.activeControls ? Font.Medium : Font.Normal; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: root.accepted(root.calendarName, root.calendarDescription, root.ignoreAlerts) }
        }
    }
}

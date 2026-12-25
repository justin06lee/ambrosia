import QtQuick
import Ambrosia

// CalDAV Calendar Get Info sheet (525x229 pt, measured offscreen from
// macOS 27.3 Calendar.app CalDAVCalendarInspector.nib).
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

    signal calendarInfoRequested()
    signal accepted(string name, string description, bool ignoreAlerts, bool affectsAvailability)
    signal cancelled()

    implicitWidth: 525
    implicitHeight: 229

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color chkOn: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    component CheckBoxRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 240

        Rectangle {
            x: 0; y: 0
            width: 16; height: 16
            radius: 4.5
            color: cb.checked ? root.chkOn : root.chkOff
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                property color g: root.chkGlyph
                onGChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = g;
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
            }
        }
        Text {
            x: 22; y: 0.5
            text: cb.label
            color: root.chkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: cb.toggled()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // 64x64 folder icon (20, 12)
        Canvas {
            x: 20; y: 12
            width: 64; height: 64
            onPaint: {
                var c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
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
            x: 92; y: 12
            text: root.headingText
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 14 })
            renderType: Text.NativeRendering
        }

        Text {
            x: 91; y: 41.5; width: 101
            horizontalAlignment: Text.AlignRight
            text: "Name:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        // Name field (198, 36, 254x26, r=7)
        Rectangle {
            x: 198; y: 36
            width: 254; height: 26
            radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7; anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.calendarName
                onTextEdited: root.calendarName = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                clip: true
            }
        }

        // Color popup button (459, 37, 41x24, r=7)
        Rectangle {
            x: 459; y: 37
            width: 41; height: 24
            radius: 7
            color: root.btnBg
            Canvas {
                x: parent.width - 20; y: 4.5
                width: 12; height: 15
                property color s: root.btnInk
                onSChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0);
                    c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4);
                    c.stroke();
                }
            }
        }

        Text {
            x: 91; y: 69.5; width: 101
            horizontalAlignment: Text.AlignRight
            text: "Description:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        // Description field (198, 68, 303x64, r=7)
        Rectangle {
            x: 198; y: 68
            width: 303; height: 64
            radius: 7
            color: root.fieldBg
            border.width: 1
            border.color: root.fieldRim
            TextEdit {
                anchors.fill: parent
                anchors.margins: 6
                text: root.calendarDescription
                onTextChanged: if (text !== root.calendarDescription) root.calendarDescription = text
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                wrapMode: TextEdit.Wrap
                renderType: Text.NativeRendering
                clip: true
            }
        }

        CheckBoxRow {
            x: 199; y: 139
            checked: root.ignoreAlerts
            label: "Ignore alerts"
            onToggled: root.ignoreAlerts = !root.ignoreAlerts
        }

        CheckBoxRow {
            x: 199; y: 161
            checked: root.affectsAvailability
            label: "Events affect availability"
            onToggled: root.affectsAvailability = !root.affectsAvailability
        }

        // Calendar Info… (20, 185, 120x24, r=7)
        Rectangle {
            x: 20; y: 185; width: 120; height: 24; radius: 7
            color: infoMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: 0.5
                anchors.verticalCenterOffset: 0.5
                text: root.matchNib ? "Calendar Info..." : "Calendar Info…"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: infoMa; anchors.fill: parent; onClicked: root.calendarInfoRequested() }
        }

        // Cancel (344, 185, 72x24, r=7)
        Rectangle {
            x: 344; y: 185; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? root.btnPressed : root.btnBg
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Cancel"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelled() }
        }

        // OK (428, 185, 72x24, r=7)
        Rectangle {
            x: 428; y: 185; width: 72; height: 24; radius: 7
            color: okMa.pressed ? root.accentPressed : (root.activeControls ? root.accentBlue : root.btnBg)
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "OK"
                color: root.activeControls ? "#ffffff" : root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: root.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa; anchors.fill: parent
                onClicked: root.accepted(root.calendarName, root.calendarDescription, root.ignoreAlerts, root.affectsAvailability)
            }
        }
    }
}

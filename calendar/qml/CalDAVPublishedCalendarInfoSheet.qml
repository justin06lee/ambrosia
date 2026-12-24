import QtQuick
import Ambrosia

// CalDAV Published Calendar Get Info sheet, pixel-matched to macOS 27.3's
// CalDAVPublishedCalendarInspector.nib (525×227 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    property string headingText: "<<do not localize>>"
    property string calendarName: ""
    property string calendarUrl: ""
    property bool ignoreAlerts: true
    property bool affectsAvailability: true

    signal accepted(string name, bool ignoreAlerts, bool affectsAvailability)
    signal cancelled()

    width: 525
    height: 227
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color chkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color chkFill: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color accentBlue: "#017aff"

    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            const c = getContext("2d");
            if (!c) return;
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#48b6ee";
            c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
            c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
            const g = c.createLinearGradient(0, 17, 0, 56);
            g.addColorStop(0, "#6ed2fb");
            g.addColorStop(1, "#3baee9");
            c.fillStyle = g;
            c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
        }
    }

    Text {
        x: 92
        y: 20
        width: 413
        text: root.headingText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 14 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 192 - implicitWidth
        y: 49.5
        text: "Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 199
        y: 44
        width: 258
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.calendarName
            onTextEdited: root.calendarName = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Rectangle {
        x: 464
        y: 45
        width: 41
        height: 24
        radius: 6
        color: root.ctrlFill

        Canvas {
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#e5e5e5" : "#262626";
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5);
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }
    }

    Text {
        x: 192 - implicitWidth
        y: 77.5
        text: "URL:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 200
        y: 77
        width: 305
        height: 56
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            readOnly: true
            wrapMode: TextEdit.WrapAnywhere
            text: root.calendarUrl
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
        }
    }

    component CheckRow: Item {
        id: cr
        property bool checked: true
        property string label: ""
        signal toggled()
        width: 240
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: cr.checked ? root.chkFill : root.chkOff
            Canvas {
                visible: cr.checked
                anchors.fill: parent
                property color tick: root.chkTick
                onTickChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = tick;
                    c.lineWidth = 1.9;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(4.0, 8.5);
                    c.lineTo(6.8, 11.4);
                    c.lineTo(12.2, 4.8);
                    c.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
        Text {
            x: 22
            y: 0.5
            text: cr.label
            color: root.chkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: cr.toggled()
        }
    }

    CheckRow {
        x: 200
        y: 141
        checked: root.ignoreAlerts
        label: "Ignore alerts"
        onToggled: root.ignoreAlerts = !root.ignoreAlerts
    }

    CheckRow {
        x: 200
        y: 163
        checked: root.affectsAvailability
        label: "Events affect availability"
        onToggled: root.affectsAvailability = !root.affectsAvailability
    }

    Rectangle {
        x: 349
        y: 183
        width: 72
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 433
        y: 183
        width: 72
        height: 24
        radius: 6
        color: root.activeControls ? root.accentBlue : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.activeControls ? "#ffffff" : root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.calendarName, root.ignoreAlerts, root.affectsAvailability)
        }
    }
}

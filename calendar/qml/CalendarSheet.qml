import QtQuick
import QtQuick.Effects
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// Calendar Get Info sheet, matched to macOS 27.3 Calendar's LocalCalendarInspector.nib
// (526×224 pt): 64 pt app icon, bold title, Name field + 41×24 color pop-up beside it,
// multi-line Description box, Ignore alerts checkbox, and Publish… / Cancel / OK buttons.
Rectangle {
    id: sheet

    property var window: null
    property bool matchNib: false
    property string headingOverride: ""
    // The calendar it is about.
    property string about: ""
    property string tint: Logic.blue
    property string descriptionText: ""
    property bool ignoreAlerts: false
    property bool colorMenuOpen: false
    signal publishRequested(string calendarId)

    function edit(id) {
        const calendar = window ? window.calendarOf(id) : null;
        if (calendar === null)
            return;
        about = id;
        tint = calendar.color;
        name.text = calendar.name;
        descriptionText = calendar.description ?? "";
        descEdit.text = descriptionText;
        ignoreAlerts = !!calendar.ignoreAlerts;
        colorMenuOpen = false;
        open();
    }
    function open() {
        visible = true;
        name.forceActiveFocus();
        name.selectAll();
    }
    function finish(keep) {
        if (!visible)
            return;
        visible = false;
        colorMenuOpen = false;
        const wanted = name.text.trim();
        if (keep && wanted !== "" && window)
            window.updateCalendar(about, wanted, tint);
        if (window && window.takeKeys)
            window.takeKeys();
    }

    visible: false
    radius: window ? window.corner : 0
    color: matchNib ? "transparent" : Look.dim
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onWheel: (wheel) => wheel.accepted = true
        onPressed: sheet.colorMenuOpen = false
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 526
        height: 224
        radius: sheet.matchNib ? 0 : 16
        color: sheet.matchNib ? (Theme.dark ? "#242222" : "#ffffff") : Look.cardFill
        border.width: sheet.matchNib ? 0 : 1
        border.color: Look.formRim
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onEscapePressed: {
            if (sheet.colorMenuOpen)
                sheet.colorMenuOpen = false;
            else
                sheet.finish(false);
        }
        Keys.onReturnPressed: sheet.finish(true)
        Keys.onEnterPressed: sheet.finish(true)

        Image {
            x: 20
            y: 20
            width: 64
            height: 64
            sourceSize: Qt.size(128, 128)
            source: "file:///usr/share/icons/Ambrosia/apps/scalable/org.ambrosia.calendar.svg"
        }

        Label {
            x: 99
            y: 20
            width: 407
            elide: Text.ElideRight
            text: sheet.headingOverride !== "" ? sheet.headingOverride : ("“" + ((sheet.window ? sheet.window.calendarOf(sheet.about)?.name : null) ?? name.text) + "” Info")
            font.pixelSize: 14
            font.weight: 700
            color: sheet.matchNib ? (Theme.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Label {
            x: 172 - width
            y: 51
            text: "Name:"
            font.pixelSize: 13
            color: sheet.matchNib ? (Theme.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Rectangle {
            id: nameBox
            x: 178.5
            y: 46
            width: 277.5
            height: 26
            radius: 6
            color: sheet.matchNib ? (Theme.dark ? "#171717" : "#ffffff") : Look.field
            border.width: 1
            border.color: name.activeFocus ? "transparent" : (sheet.matchNib ? (Theme.dark ? "#3f3e3e" : "#e0e0e0") : Look.fieldRim)
            Rectangle {
                visible: name.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: nameBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextInput {
                id: name
                x: 7
                width: parent.width - 14
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: "Name"
            }
        }

        // Color swatch pop-up button (x=465, y=46, 41×24, r=6)
        Rectangle {
            id: colorPop
            x: 465
            y: 46
            width: 41
            height: 24
            radius: 6
            color: colorMouse.pressed ? (Theme.dark ? "#4a4949" : "#dfdfdf") : (Theme.dark ? "#3b3a3a" : "#efefef")
            Accessible.role: Accessible.ComboBox
            Accessible.name: "Color"

            Rectangle {
                visible: !sheet.matchNib && sheet.tint !== ""
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: sheet.tint
            }
            Canvas {
                x: 24
                y: 0
                width: 12
                height: 24
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = Theme.dark ? "#e5e5e5" : "#303030";
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.5, 10.0); ctx.lineTo(6.0, 6.5); ctx.lineTo(9.5, 10.0);
                    ctx.moveTo(2.5, 14.0); ctx.lineTo(6.0, 17.5); ctx.lineTo(9.5, 14.0);
                    ctx.stroke();
                }
            }
            MouseArea {
                id: colorMouse
                anchors.fill: parent
                onClicked: sheet.colorMenuOpen = !sheet.colorMenuOpen
            }
        }

        Label {
            x: 172 - width
            y: 84
            text: "Description:"
            font.pixelSize: 13
            color: sheet.matchNib ? (Theme.dark ? "#fbfbfb" : "#050505") : Look.text
        }

        Rectangle {
            id: descBox
            x: 178.5
            y: 80
            width: 328.5
            height: 58
            radius: 6
            color: sheet.matchNib ? (Theme.dark ? "#171717" : "#ffffff") : Look.field
            border.width: 1
            border.color: descEdit.activeFocus ? "transparent" : (sheet.matchNib ? (Theme.dark ? "#3f3e3e" : "#e0e0e0") : Look.fieldRim)
            Rectangle {
                visible: descEdit.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: descBox.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Look.focusRing
            }
            TextEdit {
                id: descEdit
                anchors { fill: parent; margins: 6 }
                wrapMode: TextEdit.Wrap
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                onTextChanged: sheet.descriptionText = text
            }
        }

        // Ignore alerts checkbox (x=179.5, y=145.5)
        Item {
            id: ignoreRow
            x: 179.5
            y: 145.5
            width: 160
            height: 18
            Accessible.role: Accessible.CheckBox
            Accessible.name: "Ignore alerts"
            Accessible.checked: sheet.ignoreAlerts

            Rectangle {
                id: chkBox
                x: 0
                y: 0.5
                width: 16
                height: 16
                radius: 4.5
                color: sheet.ignoreAlerts ? (Theme.dark ? "#0d7eff" : "#0078fb") : (Theme.dark ? "#403f3f" : "#ebebeb")
                Canvas {
                    visible: sheet.ignoreAlerts
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = "#ffffff";
                        ctx.lineWidth = 1.9;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Label {
                x: 22
                y: 0.5
                text: "Ignore alerts"
                font.pixelSize: 13
                color: sheet.matchNib ? (Theme.dark ? "#fbfbfb" : "#050505") : Look.text
            }
            MouseArea {
                anchors.fill: parent
                onClicked: sheet.ignoreAlerts = !sheet.ignoreAlerts
            }
        }

        Rectangle {
            x: 20
            y: 180
            width: 79
            height: 24
            radius: 6
            color: pubMouse.pressed ? (Theme.dark ? "#4a4949" : "#dfdfdf") : (Theme.dark ? "#3b3a3a" : "#efefef")
            Text {
                anchors.centerIn: parent
                text: "Publish…"
                color: Theme.dark ? "#e5e5e5" : "#303030"
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: pubMouse
                anchors.fill: parent
                onClicked: sheet.publishRequested(sheet.about)
            }
        }

        Row {
            x: 350
            y: 180
            spacing: 12
            Rectangle {
                width: 72; height: 24; radius: 6
                color: cancelMouse.pressed ? (Theme.dark ? "#4a4949" : "#dfdfdf") : (Theme.dark ? "#3b3a3a" : "#efefef")
                Text { anchors.centerIn: parent; text: "Cancel"; color: Theme.dark ? "#e5e5e5" : "#303030"; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
                MouseArea { id: cancelMouse; anchors.fill: parent; onClicked: sheet.finish(false) }
            }
            Rectangle {
                width: 72; height: 24; radius: 6
                color: okMouse.pressed ? "#0066d6" : "#017aff"
                Text { anchors.centerIn: parent; text: "OK"; color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering }
                MouseArea { id: okMouse; anchors.fill: parent; onClicked: sheet.finish(true) }
            }
        }

        // Pop-up color picker dropdown anchored beneath colorPop
        Rectangle {
            visible: sheet.colorMenuOpen
            x: colorPop.x - 95
            y: colorPop.y + colorPop.height + 4
            width: 136
            height: colorCol.implicitHeight + 10
            radius: 10
            color: Look.dark ? "#2c2c2c" : "#ffffff"
            border.width: 0.5
            border.color: Look.formRim
            z: 20

            Column {
                id: colorCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 5 }
                spacing: 1
                Repeater {
                    model: Logic.colors
                    Rectangle {
                        required property var modelData
                        readonly property bool chosen: modelData.value === sheet.tint
                        width: parent.width
                        height: 22
                        radius: 6
                        color: cmArea.containsMouse ? Theme.accent.bg : "transparent"
                        Row {
                            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                            spacing: 8
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10; height: 10; radius: 5
                                color: modelData.value
                            }
                            Label {
                                text: modelData.name
                                font.pixelSize: 13
                                color: cmArea.containsMouse ? "#ffffff" : Look.text
                            }
                        }
                        MouseArea {
                            id: cmArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.tint = modelData.value;
                                sheet.colorMenuOpen = false;
                            }
                        }
                    }
                }
            }
        }
    }
}

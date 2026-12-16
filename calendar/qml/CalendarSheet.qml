import QtQuick
import QtQuick.Effects
import Ambrosia
import Calendar
import "calendar.mjs" as Logic

// A calendar's name and color, on a card over the dimmed window (Get
// Info, from the calendar list). Return keeps what it says, Escape leaves
// the calendar as it was. (Ours, in a Mac's manner.)
Rectangle {
    id: sheet

    required property var window
    // The calendar it is about.
    property string about: ""
    property string tint: Logic.blue

    function edit(id) {
        const calendar = window.calendarOf(id);
        if (calendar === null)
            return;
        about = id;
        tint = calendar.color;
        name.text = calendar.name;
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
        const wanted = name.text.trim();
        if (keep && wanted !== "")
            window.updateCalendar(about, wanted, tint);
        window.takeKeys();
    }

    visible: false
    radius: window.corner
    color: Look.dim
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 400
        height: 176
        radius: 16
        color: Look.cardFill
        border.width: 1
        border.color: Look.formRim
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onEscapePressed: sheet.finish(false)
        Keys.onReturnPressed: sheet.finish(true)
        Keys.onEnterPressed: sheet.finish(true)

        Label {
            x: 22
            y: 18
            width: parent.width - 44
            elide: Text.ElideRight
            text: "“" + (sheet.window.calendarOf(sheet.about)?.name ?? "") + "” Info"
            style: Theme.text.headline
        }
        Label {
            x: 84 - width
            y: 59 - height / 2
            text: "Name:"
        }
        Rectangle {
            id: nameBox
            x: 92
            y: 47
            width: parent.width - x - 22
            height: 24
            radius: 6
            color: Look.field
            border.width: 1
            border.color: name.activeFocus ? "transparent" : Look.fieldRim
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
        Label {
            x: 84 - width
            y: 96 - height / 2
            text: "Color:"
        }
        Row {
            x: 92
            y: 85
            spacing: 4
            Repeater {
                model: Logic.colors
                Item {
                    id: dot
                    required property var modelData
                    readonly property bool chosen: modelData.value === sheet.tint
                    width: 22
                    height: 22
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: chosen
                    // The chosen one stands in a ring of its color.
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: "transparent"
                        border.width: 2
                        border.color: dot.modelData.value
                        visible: dot.chosen
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: dot.chosen ? 14 : 18
                        height: width
                        radius: width / 2
                        color: dot.modelData.value
                    }
                    MouseArea { anchors.fill: parent; onClicked: sheet.tint = dot.modelData.value }
                }
            }
        }
        Row {
            x: parent.width - width - 22
            y: parent.height - 24 - 20
            spacing: 10
            PushButton { text: "Cancel"; implicitWidth: 72; onClicked: sheet.finish(false) }
            PushButton { text: "OK"; implicitWidth: 72; primary: true; onClicked: sheet.finish(true) }
        }
    }
}

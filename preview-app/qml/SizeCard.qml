import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Tools ▸ Adjust Size…: the window dims and a card asks for the picture's
// width and height in pixels, the one following the other while Scale
// proportionally is checked, and says what share of its size that is.
// Return is OK, Escape Cancel. A Mac's is a sheet with units, resolution
// and Fit into; this is from memory of it, not measured (it is Preview's
// own sheet: it can't be raised behind everything).
Rectangle {
    id: sheet

    required property var window
    property size was: Qt.size(0, 0)
    property bool locked: true
    property var then: null
    readonly property int across: parseInt(wide.input.text) || 0
    readonly property int down: parseInt(tall.input.text) || 0
    readonly property bool fine: across >= 1 && down >= 1 && across <= 30000 && down <= 30000
    // One side typed: the other follows while they are held together.
    // (Read from the field itself: `across` and `down` hear of the typing
    // only after the field's own signal.)
    function follow(typedWidth) {
        if (!locked || was.width <= 0 || was.height <= 0)
            return;
        const typed = parseInt((typedWidth ? wide : tall).input.text) || 0;
        if (typed < 1)
            return;
        if (typedWidth)
            tall.input.text = Math.max(1, Math.round(typed * was.height / was.width));
        else
            wide.input.text = Math.max(1, Math.round(typed * was.width / was.height));
    }

    function ask(size, then) {
        was = size;
        locked = true;
        wide.input.text = size.width;
        tall.input.text = size.height;
        sheet.then = then;
        visible = true;
        wide.input.forceActiveFocus();
        wide.input.selectAll();
    }
    function done(ok) {
        if (ok && !fine)
            return;
        const then = sheet.then, across = sheet.across, down = sheet.down;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (ok && then)
            then(across, down);
    }

    visible: false
    radius: window.corner
    color: "#33000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    component Field: Rectangle {
        id: field
        property alias input: entry
        property string name
        signal typed()
        width: 76
        height: 22
        radius: 6
        color: Theme.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: entry.activeFocus ? "transparent" : (Theme.dark ? "#313030" : "#eeeeee")
        Accessible.role: Accessible.EditableText
        Accessible.name: name
        Rectangle {
            visible: entry.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: field.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Theme.dark ? "#2c6f9d" : "#97b7fb"
        }
        TextInput {
            id: entry
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: Theme.color.label.primary
            selectionColor: Theme.accent.highlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            clip: true
            validator: IntValidator { bottom: 1; top: 30000 }
            onTextEdited: field.typed()
            Keys.onReturnPressed: sheet.done(true)
            Keys.onEnterPressed: sheet.done(true)
            Keys.onEscapePressed: sheet.done(false)
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 280
        height: column.height + 36
        radius: 16
        color: Theme.dark ? "#312d29" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#4a4744" : "#14000000"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }

        Column {
            id: column
            x: 18
            y: 18
            width: parent.width - 36
            spacing: 10

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Adjust Size"
                style: Theme.text.headline
            }
            Item {
                width: parent.width
                height: 22
                Label { width: 78; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Width:" }
                Field {
                    id: wide
                    x: 86
                    name: "Width"
                    input.KeyNavigation.tab: tall.input
                    input.KeyNavigation.backtab: tall.input
                    onTyped: sheet.follow(true)
                }
                Label { x: 170; anchors.verticalCenter: parent.verticalCenter; text: "pixels" }
            }
            Item {
                width: parent.width
                height: 22
                Label { width: 78; horizontalAlignment: Text.AlignRight; anchors.verticalCenter: parent.verticalCenter; text: "Height:" }
                Field {
                    id: tall
                    x: 86
                    name: "Height"
                    input.KeyNavigation.tab: wide.input
                    input.KeyNavigation.backtab: wide.input
                    onTyped: sheet.follow(false)
                }
                Label { x: 170; anchors.verticalCenter: parent.verticalCenter; text: "pixels" }
            }
            PrefCheck {
                x: 86
                text: "Scale proportionally"
                checked: sheet.locked
                onToggled: {
                    sheet.locked = !sheet.locked;
                    // Checked again: the height follows the width as it stands.
                    sheet.follow(true);
                }
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: !sheet.fine || sheet.was.width <= 0 ? " "
                    : "Resulting size: " + Math.round(100 * Math.sqrt((sheet.across * sheet.down) / (sheet.was.width * sheet.was.height))) + " percent of "
                      + sheet.was.width + " × " + sheet.was.height
            }
            Row {
                spacing: 8
                PushButton { width: (column.width - 8) / 2; height: 28; text: "Cancel"; onClicked: sheet.done(false) }
                PushButton { width: (column.width - 8) / 2; height: 28; text: "OK"; primary: true; enabled: sheet.fine; onClicked: sheet.done(true) }
            }
        }
    }
}

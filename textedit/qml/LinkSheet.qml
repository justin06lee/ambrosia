import QtQuick
import QtQuick.Effects
import Ambrosia
import TextEditor

// Edit ▸ Link…: AppKit's Link Destination sheet, measured from macOS 27's
// in Dark (its views' frames, and a capture for the colors): the window
// dims a little and a card 350 by 135 in its middle asks where the link
// leads, in a field three lines tall, over Remove Link, Cancel and OK,
// small controls all (11, buttons 20 tall). Return is OK, Escape Cancel.
// Light colors are ours.
Rectangle {
    id: sheet

    required property var window
    // Called with the address as typed, or "" to take the link away.
    property var then: null

    function ask(link, then) {
        field.text = link;
        sheet.then = then;
        visible = true;
        field.forceActiveFocus();
        field.selectAll();
    }
    function answer(what) {
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (then && what !== null)
            then(what);
    }

    visible: false
    radius: window.corner
    color: Theme.dark ? "#20000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 350
        height: 135
        radius: 16
        color: Theme.dark ? "#2c2421" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#463f3c" : "#e8e8e8"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }

        Label {
            x: 20
            y: 20
            text: "Link destination:"
            style: Theme.text.caption
        }
        Rectangle {
            x: 20
            y: 42
            width: 310
            height: 47
            radius: 6
            color: Theme.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: field.activeFocus ? "transparent" : (Theme.dark ? "#44413e" : "#e8e8e8")
            // The ring a Mac draws round the field that has the keys.
            Rectangle {
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                visible: field.activeFocus
                color: "transparent"
                border.width: 3
                border.color: Theme.dark ? "#2a6c99" : "#97b7fb"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onPressed: {
                    field.forceActiveFocus();
                    field.cursorPosition = field.length;
                }
            }
            TextEdit {
                id: field
                x: 4
                y: 4
                width: parent.width - 8
                height: parent.height - 8
                clip: true
                wrapMode: TextEdit.WrapAnywhere
                textFormat: TextEdit.PlainText
                font.family: Theme.uiFont
                font.pixelSize: Theme.text.caption.size
                color: Theme.color.label.primary
                selectionColor: Theme.accent.highlight
                selectedTextColor: Theme.color.label.primary
                renderType: Text.NativeRendering
                selectByMouse: true
                Keys.onReturnPressed: sheet.answer(field.text)
                Keys.onEnterPressed: sheet.answer(field.text)
                Keys.onEscapePressed: sheet.answer(null)
                Keys.onTabPressed: (event) => event.accepted = true
            }
        }
        PushButton {
            x: 20
            y: 99
            width: 86.5
            small: true
            face: Theme.dark ? "#3f3835" : "#efefef"
            text: "Remove Link"
            onClicked: sheet.answer("")
        }
        PushButton {
            x: 210
            y: 99
            width: 56
            small: true
            face: Theme.dark ? "#3f3835" : "#efefef"
            text: "Cancel"
            onClicked: sheet.answer(null)
        }
        PushButton {
            x: 274
            y: 99
            width: 56
            small: true
            primary: true
            text: "OK"
            onClicked: sheet.answer(field.text)
        }
    }
}

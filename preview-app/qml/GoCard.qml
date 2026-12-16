import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Go ▸ Go to Page… (⌥⌘G), pixel-matched to macOS 26 Preview's 184×92 pt sheet
// (radius 16): "Go to page:" (11 pt) beside a 74.5×22 left-aligned text field
// with 3 pt focus ring, and two 66×24 rectangular buttons (Cancel, OK).
Rectangle {
    id: sheet

    required property var window
    property int pages: 1
    property var then: null
    readonly property int page: parseInt(entry.text) || 0
    readonly property bool fine: page >= 1 && page <= pages

    function ask(current, pages, then) {
        sheet.pages = pages;
        entry.text = current;
        sheet.then = then;
        visible = true;
        entry.forceActiveFocus();
        entry.selectAll();
    }
    function done(ok) {
        const typed = parseInt(entry.text) || 0;
        if (ok && (typed < 1 || typed > pages))
            return;
        const then = sheet.then;
        sheet.then = null;
        visible = false;
        window.takeKeys();
        if (ok && then)
            then(typed);
    }

    visible: false
    radius: window.corner
    color: Theme.dark ? "#20000000" : "#2d000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 184
        height: 92
        radius: 16
        color: Theme.dark ? "#2b231f" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#3d3733" : "#e8e8e8"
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
            x: 20.5
            anchors.verticalCenter: pageBox.verticalCenter
            text: "Go to page:"
            style: Theme.text.caption
            color: Theme.dark ? "#e4e4e4" : "#262626"
        }

        Rectangle {
            id: pageBox
            x: 89.5
            y: 20
            width: 74.5
            height: 22
            radius: 5
            color: Theme.dark ? "#191818" : "#ffffff"
            border.width: 1
            border.color: entry.activeFocus ? "transparent" : (Theme.dark ? "#313030" : "#dcdcdc")
            Accessible.role: Accessible.EditableText
            Accessible.name: "Page"
            Rectangle {
                visible: entry.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 8
                color: "transparent"
                border.width: 3
                border.color: Theme.dark ? "#296b99" : "#97b7fb"
            }
            TextInput {
                id: entry
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignLeft
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Theme.dark ? "#e4e4e4" : "#262626"
                selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                selectedTextColor: Theme.dark ? "#e4e4e4" : "#262626"
                selectByMouse: true
                clip: true
                validator: IntValidator { bottom: 1; top: 99999 }
                Keys.onReturnPressed: sheet.done(true)
                Keys.onEnterPressed: sheet.done(true)
                Keys.onEscapePressed: sheet.done(false)
            }
        }

        PushButton {
            x: 20
            y: 48
            width: 66
            height: 24
            radius: 6
            face: Theme.dark ? "#3e3734" : "#efefef"
            text: "Cancel"
            onClicked: sheet.done(false)
        }
        PushButton {
            x: 98
            y: 48
            width: 66
            height: 24
            radius: 6
            text: "OK"
            primary: true
            enabled: sheet.fine
            onClicked: sheet.done(true)
        }
    }
}

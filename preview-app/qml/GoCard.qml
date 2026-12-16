import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Go ▸ Go to Page…: the window dims and a card asks which page, of how
// many. Return goes, Escape doesn't. A Mac's is a small sheet under the
// toolbar; this is the card our other questions are, not measured.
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
    color: "#33000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 260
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
            spacing: 12

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Go to Page"
                style: Theme.text.headline
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Rectangle {
                    id: pageBox
                    width: 64
                    height: 22
                    radius: 6
                    color: Theme.dark ? "#181818" : "#ffffff"
                    border.width: 1
                    border.color: entry.activeFocus ? "transparent" : (Theme.dark ? "#313030" : "#eeeeee")
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Page"
                    Rectangle {
                        visible: entry.activeFocus
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: pageBox.radius + 3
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
                        validator: IntValidator { bottom: 1; top: 99999 }
                        Keys.onReturnPressed: sheet.done(true)
                        Keys.onEnterPressed: sheet.done(true)
                        Keys.onEscapePressed: sheet.done(false)
                    }
                }
                Label { anchors.verticalCenter: parent.verticalCenter; text: "of " + sheet.pages; color: Theme.color.label.secondary }
            }
            Row {
                spacing: 8
                PushButton { width: (column.width - 8) / 2; height: 28; text: "Cancel"; onClicked: sheet.done(false) }
                PushButton { width: (column.width - 8) / 2; height: 28; text: "OK"; primary: true; enabled: sheet.fine; onClicked: sheet.done(true) }
            }
        }
    }
}

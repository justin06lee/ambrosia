import QtQuick
import QtQuick.Effects
import Ambrosia
import TextEditor

// One of AppKit's small sheets over a document window, as the Link
// Destination sheet was measured (LinkSheet.qml): the window dims a
// little and a card in its middle asks, small controls all. What goes on
// the card is written inside; Return is `accepted`, Escape `cancelled`,
// whichever of its fields has the keys.
Rectangle {
    id: sheet

    required property var window
    property real cardWidth: 300
    property real cardHeight: 200
    default property alias content: card.data
    signal accepted()
    signal cancelled()

    function show(first) {
        visible = true;
        (first ?? card).forceActiveFocus();
    }
    function hide() {
        visible = false;
        window.takeKeys();
    }

    visible: false
    radius: window.corner
    color: Theme.dark ? "#1c000000" : "#14000000"
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: sheet.cardWidth
        height: sheet.cardHeight
        radius: 16
        color: Theme.dark ? "#292321" : "#f7f7f7"
        border.width: 0.5
        border.color: Theme.dark ? "#33ffffff" : "#26000000"
        focus: true
        Keys.onReturnPressed: sheet.accepted()
        Keys.onEnterPressed: sheet.accepted()
        Keys.onEscapePressed: sheet.cancelled()
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        // (A click on the card itself leaves the keys with its field.)
        MouseArea { anchors.fill: parent; z: -1 }
    }
}

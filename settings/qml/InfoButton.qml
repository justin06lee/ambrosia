import QtQuick
import Ambrosia
import Settings

// The ⓘ at a row's end that opens its details (Battery Health, a user):
// 17 points, in secondary text.
Item {
    id: button

    signal clicked()

    width: 14
    height: 14
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Show Detail")
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    Rectangle {
        visible: button.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        radius: height / 2
        color: "transparent"
        border.width: 2.5
        border.color: Theme.accentName === "blue"
            ? (Look.dark ? "#286d9b" : "#97b7fb")
            : Qt.alpha(Theme.accent.bg, Look.dark ? 0.55 : 0.42)
    }

    Glyph {
        anchors.centerIn: parent
        name: "info"
        size: 13.5
        color: Theme.color.label.secondary
    }
    MouseArea {
        anchors.fill: parent
        onClicked: button.clicked()
    }
}

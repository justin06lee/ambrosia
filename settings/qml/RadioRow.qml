import QtQuick
import Ambrosia
import Settings

// A radio button and its label, as Appearance's scroll bar choices: 16 round,
// filled in the accent with a white dot when chosen, the label 21 from its left.
Item {
    id: row

    property string text
    property bool checked: false
    signal clicked()

    implicitWidth: 21 + label.implicitWidth
    implicitHeight: 22.5
    activeFocusOnTab: enabled
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: checked
    Keys.onPressed: (event) => {
        if (enabled && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
            row.clicked();
            event.accepted = true;
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: 8
        color: row.checked && row.enabled ? Look.accentBlue : Look.face
        border.width: !row.checked && (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.dark ? "#8e8d8b" : "#5c5b5a"
        opacity: row.enabled ? 1 : 0.6
        Rectangle {
            visible: row.activeFocus && row.focusReason === Qt.TabFocusReason
            anchors.fill: parent
            anchors.margins: -2.5
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: Look.focusRing
        }
        Rectangle {
            visible: row.checked
            anchors.centerIn: parent
            width: 6
            height: 6
            radius: 3
            color: row.enabled ? Theme.accent.fg : Theme.color.label.secondary
        }
    }
    Label {
        id: label
        x: 21
        anchors.verticalCenter: parent.verticalCenter
        opacity: row.enabled ? 1 : 0.45
        text: row.text
    }
    MouseArea {
        anchors.fill: parent
        enabled: row.enabled
        onClicked: row.clicked()
    }
}

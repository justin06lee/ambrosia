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
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: checked

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: 8
        color: row.checked && row.enabled ? Look.accentBlue : Look.face
        opacity: row.enabled ? 1 : 0.6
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

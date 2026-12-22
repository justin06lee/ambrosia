import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMOptionSwitchItemView.nib (414x18).
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 18
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string optionName: "<option name>"
    property bool checked: false
    signal toggled(bool value)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color trackOff: dark ? "#393838" : "#e6e6e6"
    readonly property color trackOn: "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 12; y: 1; width: 344; height: 16
        text: root.optionName
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // macOS 27.3 Liquid Glass capsule NSSwitch (36x16, 21x13 elongated knob)
    Rectangle {
        x: 366; y: 1; width: 36; height: 16; radius: 8
        color: root.checked ? root.trackOn : root.trackOff

        Rectangle {
            x: root.checked ? 13.5 : 1.5
            y: 1.5
            width: 21; height: 13; radius: 6.5
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}

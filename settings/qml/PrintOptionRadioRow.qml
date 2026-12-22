import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingUI.bundle/PMOptionRadioButtonView.nib (414x16).
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string optionName: "<option name>"
    property bool selected: false
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color radioOff: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOn: dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color inkControl: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 20; y: 0; width: 16; height: 16; radius: 8
        color: root.selected ? root.radioOn : root.radioOff
        Rectangle {
            visible: root.selected
            anchors.centerIn: parent
            width: 6; height: 6; radius: 3
            color: root.radioDot
        }
    }

    Text {
        x: 42; y: 0; width: 360; height: 16
        text: root.optionName
        color: root.inkControl
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

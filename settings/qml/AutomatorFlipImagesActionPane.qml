import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int flipMode: 0 // 0=Horizontally, 1=Vertically, 2=Both

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color radioOnDot: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 266
    implicitHeight: 96

    Rectangle { anchors.fill: parent; color: root.groundColor }

    component FlipRadio: Item {
        property string label: ""
        property int idx: 0
        x: 10; width: 100; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 7
            color: root.flipMode === parent.idx ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.flipMode === parent.parent.idx
                anchors.centerIn: parent; width: 5; height: 5; radius: 2.5
                color: root.radioOnDot
            }
        }
        Text {
            x: 19; y: -0.5; height: 15; verticalAlignment: Text.AlignVCenter
            text: parent.label; font.family: Theme.uiFont; font.pixelSize: 11; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.flipMode = parent.idx }
    }

    FlipRadio { y: 25; label: "Horizontally"; idx: 0 }
    FlipRadio { y: 41; label: "Vertically"; idx: 1 }
    FlipRadio { y: 57; label: "Both"; idx: 2 }

    Text {
        x: 119; y: 74; width: 42; height: 14; verticalAlignment: Text.AlignVCenter
        text: "Before"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }
    Text {
        x: 195; y: 74; width: 34; height: 14; verticalAlignment: Text.AlignVCenter
        text: "After"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk
    }
}

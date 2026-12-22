import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string placeholderText: "Your document contents here"

    implicitWidth: 507
    implicitHeight: 413
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color textColor: root.dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 131
        y: 196
        width: 245.5
        height: 21
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.placeholderText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Normal
    }
}

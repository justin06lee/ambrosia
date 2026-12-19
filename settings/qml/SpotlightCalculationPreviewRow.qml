// macOS 26 Spotlight calculation/conversion preview value row (CalculationPreview+Legacy-view-314x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 314
    implicitHeight: 24

    property bool isDark: Theme.dark
    property string resultText: "10 lbs"
    signal resultActivated(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 3.5; y: 0
        width: parent.width - 7
        elide: Text.ElideRight
        text: root.resultText
        font.family: Theme.uiFont
        font.pixelSize: 21
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.resultActivated(root.resultText)
    }
}

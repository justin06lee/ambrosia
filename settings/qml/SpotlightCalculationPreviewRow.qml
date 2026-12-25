// macOS 27.3 Spotlight calculation/conversion preview value row (CalculationPreview+Legacy-view-314x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 314
    implicitHeight: 24

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string resultText: "10 lbs"
    signal resultActivated(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 3.5; y: -1
        width: parent.width - 7
        horizontalAlignment: Text.AlignLeft
        elide: Text.ElideRight
        text: root.resultText
        font.family: Theme.uiFont
        font.pixelSize: 21
        font.variableAxes: ({ opsz: 21 })
        color: root.dark ? "#d2d2d2" : "#404040"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.resultActivated(root.resultText)
    }
}

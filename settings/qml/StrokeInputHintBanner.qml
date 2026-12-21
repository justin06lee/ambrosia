// StrokeInputHintBanner.qml — Chinese Stroke Input Method key-mapping hint banner
// Reference: macOS 27.3 CIMStrokeInformationView-view-231x59
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 231
    implicitHeight: 59
    width: implicitWidth
    height: implicitHeight

    property string headingText: "Type strokes to get candidates"
    property string strokesLegend: "\u4e00 (h), \u4e28 (s), \u4e3f (p), \u4e36 (n), \u4e5b (z), any (x)"

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#828181" : "#919191"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12.5
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 33.5
        text: root.strokesLegend
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }
}

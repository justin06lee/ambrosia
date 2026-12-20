// ColorSyncGammaCurvePane.qml — ColorSync ICC profile tone response curve (curv) tag view
// Nib: ColorSync Utility.app/CurvTag-view-342x366 (342x366)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 342
    implicitHeight: 366
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string gammaLabel: "Gamma 2.000"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 130; y: 20; width: 81.5; height: 15
        horizontalAlignment: Text.AlignRight
        text: root.gammaLabel
        font.family: Theme.uiFont; font.pixelSize: 12
        color: root.labelText
    }
}

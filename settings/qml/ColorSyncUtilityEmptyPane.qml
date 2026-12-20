// ColorSyncUtilityEmptyPane.qml — macOS 27.3 Golden Gate ColorSync Utility empty placeholder pane
// Nib: ColorSync Utility.app/CSUtilities-win-590x400 (590x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 590
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: "Select a utility first."

    Text {
        anchors.centerIn: parent
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        color: "#686868"
    }
}

import QtQuick
import Ambrosia 1.0

// Dictation recognition live text glass balloon — macOS 27.3 Golden Gate
// SpeechObjects.framework/DictationServices.framework/SORecognitionTextBalloon_Glass.nib (194x23).
Item {
    id: root
    implicitWidth: 194
    implicitHeight: 23

    property bool dark: Theme.dark
    property bool matchNib: false
    property string recognizedText: "Listening…"

    readonly property color bgColor: dark ? "#3a3a3a" : "#e4e4e4"
    readonly property color inkColor: dark ? "#b6b6b6" : "#656565"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 9
        y: 4
        width: 176
        height: 14
        text: root.matchNib ? "<<DO NOT LOCALIZE>>" : root.recognizedText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.inkColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}

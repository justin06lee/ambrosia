import QtQuick
import Ambrosia

// macOS 26 Chinese Specialized Vocabularies Pane — pixel-matched to CIMExpertDictionariesPreferencesModule-view-400x387 (400x387pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string heading: "Specialized vocabularies:"
    property var vocabularies: []

    width: 400
    height: 387
    implicitWidth: 400
    implicitHeight: 387
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 53
        y: 21
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 53
        y: 44
        width: 331
        height: 325
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }
}

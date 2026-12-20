import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Chinese Specialized Vocabularies Pane — pixel-matched to CIMExpertDictionariesPreferencesModule-view-400x387 (400x387pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string heading: "Specialized vocabularies:"
    property var vocabularies: []

    width: 400
    height: 387
    implicitWidth: 400
    implicitHeight: 387
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 53
        y: 21
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#e5e5e5" : "#262626"
    }

    Rectangle {
        x: 53
        y: 44
        width: 331
        height: 325
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }
}

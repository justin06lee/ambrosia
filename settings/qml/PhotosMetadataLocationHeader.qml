// macOS 26 Photos Info metadata location header (IPXMetadataPlacesViewController-view-280x27-1).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 280
    implicitHeight: 27

    property bool isDark: Theme.dark
    property string locationText: "Unknown Location"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10.5
        y: 5.5
        width: parent.width - 21
        elide: Text.ElideRight
        text: root.locationText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
        renderType: Text.QtRendering
    }
}

// macOS 27.3 Golden Gate Photos Info metadata location header (IPXMetadataPlacesViewController-view-280x27-1).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 280
    implicitHeight: 27

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string locationText: "Unknown Location"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10.5
        y: 6
        width: parent.width - 21
        elide: Text.ElideRight
        text: root.locationText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.dark ? "#d2d2d2" : "#404040"
        renderType: Text.NativeRendering
    }
}

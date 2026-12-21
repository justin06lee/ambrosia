import QtQuick
import Ambrosia

// Safari Profile Extensions Settings pane (ExtensionsProfilesPreferencesViewController-view-561x230, 561x230pt).
// Measured against macOS 27.3 Safari ExtensionsProfilesPreferencesViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 561
    implicitHeight: 230
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var extensions: []

    signal extensionToggled(int index, bool enabled)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 10
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Select which extensions you would like to use with this profile."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 20
        y: 41
        width: 521
        height: 169
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.extensions
            delegate: Item {
                width: ListView.view.width
                height: 28
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: root.primaryText
                }
            }
        }
    }
}

// macOS 27.3 Spotlight Privacy empty locations list (SPEPrivacyView-view-314x199).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 314
    implicitHeight: 199
    width: implicitWidth
    height: implicitHeight
    color: embedded ? "transparent" : (dark ? "#1e1e1e" : "#f6f6f6")

    property bool dark: Theme.dark
    property bool embedded: false
    property var locations: []
    property int selectedIndex: -1
    property string emptyText: qsTr("No Locations Added")

    // Top 1pt border + 8 alternating zebra rows (22pt each, last row clipped at y=166) + bottom 1pt border at y=166
    Rectangle {
        x: 0
        y: 0
        width: root.width
        height: 167
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"
        clip: true

        Column {
            anchors.left: parent.left; anchors.leftMargin: 1
            y: 1
            width: parent.width - 2

            Repeater {
                model: Math.max(8, root.locations.length)
                Rectangle {
                    required property int index
                    objectName: index < root.locations.length ? ("spotlightPrivacyRow_" + index) : ""
                    width: parent.width
                    height: 22
                    color: (index < root.locations.length && index === root.selectedIndex)
                        ? Theme.accent.bg
                        : ((index % 2 === 0)
                            ? (root.dark ? "#1e1e1e" : "#ffffff")
                            : (root.dark ? "#292929" : "#f4f5f5"))

                    Text {
                        visible: index < root.locations.length
                        anchors.left: parent.left; anchors.leftMargin: 8
                        width: parent.width - 16
                        elide: Text.ElideMiddle
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.locations.length ? root.locations[index] : ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.variableAxes: ({ opsz: 13 })
                        color: (index < root.locations.length && index === root.selectedIndex)
                            ? "#ffffff"
                            : (root.dark ? "#fafafa" : "#060606")
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.locations.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }

        // Bottom hairline overlay to ensure clean 1pt border at y=166
        Rectangle {
            x: 0
            y: parent.height - 1
            width: parent.width
            height: 1
            color: root.dark ? "#353535" : "#e5e5e5"
        }

        Text {
            visible: root.locations.length === 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 75.5
            text: root.emptyText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#d3d3d3" : "#3d3e3e"
            renderType: Text.NativeRendering
        }
    }
}

import QtQuick
import Ambrosia

// Preview Image Metadata Inspector pane, pixel-matched to macOS 27.3
// Preview.app PVInspectorImageMetaData.nib (320×344 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int activeTab: 0
    property var tabs: ["General", "Exif", "TIFF"]
    property var metadataRows: []

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color outerRim: dark ? "#454343" : "#ececec"
    readonly property color innerRim: dark ? "#363434" : "#f4f4f4"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    implicitWidth: 320
    implicitHeight: 344
    clip: true

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Full-bleed dual-rim NSTabView box (extends past horizontal/bottom edges per nib)
    Rectangle {
        x: -10; y: 14; width: 340; height: 330; radius: 6
        color: root.outerRim
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5.5
            color: root.innerRim
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5
                color: root.cardFill
            }
        }
    }

    // Top centered tab-strip cutout pill (123.5,4.5 73.5×20 r=5)
    Rectangle {
        x: 123.5; y: 4.5; width: 73.5; height: 20; radius: 5
        color: root.ground

        Row {
            anchors.centerIn: parent
            visible: !root.matchNib
            Repeater {
                model: root.tabs
                Rectangle {
                    required property int index
                    required property string modelData
                    width: Math.max(48, Math.floor(220 / Math.max(1, root.tabs.length)))
                    height: 20
                    radius: 5
                    color: root.activeTab === index ? root.btnFill : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData
                        color: root.ctlInk
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 11 })
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = index
                    }
                }
            }
        }
    }

    // Metadata key/value list when populated at runtime
    ListView {
        x: 12; y: 34; width: parent.width - 24; height: parent.height - 42
        visible: !root.matchNib && root.metadataRows.length > 0
        clip: true
        model: root.metadataRows
        delegate: Item {
            required property var modelData
            width: ListView.view.width
            height: 20
            Text { x: 0; y: 0; width: 128; height: 20; text: parent.modelData.key || ""; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
            Text { x: 136; y: 0; width: parent.width - 136; height: 20; text: parent.modelData.value || ""; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        }
    }
}

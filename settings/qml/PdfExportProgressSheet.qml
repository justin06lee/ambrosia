// PdfExportProgressSheet.qml — macOS 27.3 Golden Gate PhotoPrintProduct PDF Export progress sheet
// Nib: PhotoPrintProduct.framework/KHProjectExportWindowController-win-400x132 (400x132)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 400
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string heading: "Exporting PDF..."
    property real progress: 0.0
    signal cancelClicked()

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color trackFill: root.dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: root.dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barFill: "#aaaaaa"

    Text {
        x: 20; y: 20; width: 360; height: 17
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 58; width: 360; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, root.progress))))
            height: parent.height
            radius: 4
            color: root.barFill
        }
    }

    Rectangle {
        x: 314; y: 92; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
}

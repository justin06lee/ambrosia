// VocabularyListSheet.qml — macOS 27.3 Accessibility Voice Control Vocabulary List sheet
// Nib: AccessibilitySettingsExtension.appex/VocabularyListWindow (274x428)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 274
    implicitHeight: 428
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var entriesModel: []
    property int selectedIndex: -1
    signal addClicked()
    signal removeClicked(int index)
    signal cancelClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    onDarkChanged: segGlyphs.requestPaint()

    Rectangle {
        x: 20; y: 20; width: 234; height: 356
        color: root.wellFill
        border.color: root.wellBorder
        border.width: 1

        ListView {
            anchors.fill: parent; anchors.margins: 1
            clip: true
            model: root.entriesModel
            delegate: Rectangle {
                width: ListView.view.width; height: 24
                color: index === root.selectedIndex ? (root.dark ? "#2c5aa0" : "#0063e1") : "transparent"
                Text {
                    anchors.left: parent.left; anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: index === root.selectedIndex ? "#ffffff" : root.labelInk
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    // + | - segmented pill (20, 384, 48x24, r: 6)
    Rectangle {
        x: 20; y: 384; width: 48; height: 24; radius: 6
        color: root.btnFill

        Canvas {
            id: segGlyphs
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                // Center divider
                ctx.fillStyle = root.segDiv
                ctx.fillRect(23.75, 5, 0.5, 14)

                // Plus & minus
                ctx.strokeStyle = root.btnInk
                ctx.lineWidth = 1.4; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(7.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.moveTo(12.0, 7.5); ctx.lineTo(12.0, 16.5)
                ctx.moveTo(31.5, 12.0); ctx.lineTo(40.5, 12.0)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { segGlyphs.requestPaint() } }
        }
        MouseArea { x: 0; y: 0; width: 24; height: 24; onClicked: root.addClicked() }
        MouseArea { x: 24; y: 0; width: 24; height: 24; onClicked: root.removeClicked(root.selectedIndex) }
    }

    Rectangle {
        x: 122.5; y: 384; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 200.5; y: 384; width: 53.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }
}

// InspectorSearchSheet.qml — macOS 26 Grapher/Resource Library Inspector search window
// Nib: ScreenReaderCore.framework/GRLInspector-win-508x622 (508x626)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 626
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string searchQuery: "Search for"
    signal searchCleared()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color glyphInk: Theme.dark ? "#8e8e93" : "#86868b"

    // Top search pill (x: 19, y: 6, 470x26, radius 13)
    Rectangle {
        x: 19; y: 6; width: 470; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: inspLens
            x: 8; y: 6; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.glyphInk
                ctx.lineWidth = 1.4; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.moveTo(8.8, 8.8); ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { inspLens.requestPaint() } }
        }

        TextInput {
            x: 26; y: 0; width: parent.width - 54; height: parent.height
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }

        // Clear (x) circle button
        Rectangle {
            x: parent.width - 20; y: 6; width: 14; height: 14; radius: 7
            color: Theme.dark ? "#989898" : "#767676"
            visible: root.searchQuery !== ""

            Canvas {
                id: inspClearX
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.fieldFill
                    ctx.lineWidth = 1.5; ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.5, 4.5); ctx.lineTo(9.5, 9.5)
                    ctx.moveTo(9.5, 4.5); ctx.lineTo(4.5, 9.5)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { inspClearX.requestPaint() } }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: { root.searchQuery = ""; root.searchCleared() }
            }
        }
    }

    // Center white inspector table well (y: 39..574)
    Rectangle {
        x: 0; y: 39; width: 508; height: 535
        color: "#ffffff"

        Rectangle { x: 0; y: 0; width: 508; height: 1; color: root.wellBorder }
        Rectangle { x: 0; y: 534; width: 508; height: 1; color: root.wellBorder }

        // Light-mode visible table header ("GRL Key")
        Item {
            visible: !Theme.dark
            x: 0; y: 1; width: 508; height: 27
            Text {
                x: 20; y: 0; height: 27
                text: "GRL Key"
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                color: "#1d1d1d"
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 500; y: 6; width: 1; height: 15; color: "#cccccc" }
            Rectangle { x: 0; y: 27; width: 508; height: 1; color: "#e5e5e5" }
        }
    }

    // Bottom status/filter input bar (y: 583..607, borderless)
    Rectangle {
        x: 0; y: 583; width: 508; height: 24; radius: 6
        color: root.fieldFill
    }
}

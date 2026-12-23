// InspectorSearchSheet.qml — macOS 27.3 Golden Gate Grapher/Resource Library Inspector search window
// Nib: Shortcut.framework/GRLInspector.nib (508x622)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 508
    implicitHeight: 622
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string searchQuery: "Search for"
    signal searchCleared()

    readonly property color labelInk: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color glyphInk: dark ? "#9c9b9b" : "#7f7f7f"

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
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphInk
                ctx.lineWidth = 1.4; ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.moveTo(8.8, 8.8); ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { inspLens.requestPaint() } }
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
            x: parent.width - 19.5; y: 6; width: 13; height: 13; radius: 6.5
            color: root.glyphInk
            visible: root.searchQuery !== ""

            Canvas {
                id: inspClearX
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.fieldFill
                    ctx.lineWidth = 1.4; ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 4.2); ctx.lineTo(8.8, 8.8)
                    ctx.moveTo(8.8, 4.2); ctx.lineTo(4.2, 8.8)
                    ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { inspClearX.requestPaint() } }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: { root.searchQuery = ""; root.searchCleared() }
            }
        }
    }

    // Center white inspector table well (y: 39..570, height 531, 1 pt border all 4 sides)
    Rectangle {
        x: 0; y: 39; width: 508; height: 531
        color: "#ffffff"
        border.width: 1
        border.color: root.wellBorder

        // Light-mode visible table header ("GRL Key")
        Item {
            visible: !root.dark
            x: 1; y: 1; width: 506; height: 28
            Text {
                x: 19; y: 0; height: 27
                text: "GRL Key"
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                color: "#242424"
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 499.5; y: 5; width: 1; height: 16; color: "#e5e5e5" }
            Rectangle { x: 0; y: 27; width: 506; height: 1; color: "#e5e5e5" }
            Rectangle { x: 0; y: 28; width: 506; height: 0.5; color: "#e5e5e5" }
        }
    }

    // Bottom status/filter input bar (y: 579..603, borderless)
    Rectangle {
        x: 0; y: 579; width: 508; height: 24; radius: 6
        color: root.fieldFill
    }
}

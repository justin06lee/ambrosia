// DirectoryEditorPane.qml — macOS 27.3 Directory Utility Directory Editor pane
// Nib: DirectoryEditorView.framework/DirectoryEditorView-view-650x500 (650x500)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 650
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string recordType: ""
    property string nodeName: ""
    property string searchQuery: ""
    property bool dirty: false
    signal refreshClicked()
    signal addClicked()
    signal removeClicked()
    signal revertClicked()
    signal saveClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color divColor: dark ? "#474646" : "#eaeaea"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderInk: dark ? "#a8a8a8" : "#8a8a8a"
    readonly property color disBorder: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color disInk: dark ? "#e0e0e0" : "#242424"
    readonly property color segGlyphInk: dark ? "#e0e0e0" : "#242424"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"

    // Top bar
    Text {
        x: 8; y: 10; height: 16
        text: "Viewing"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Record type popup
    Rectangle {
        x: 55.5; y: 8; width: 130; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 8; y: 0; width: parent.width - 24; height: parent.height
            text: root.recordType
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            id: pop1Chev
            x: parent.width - 16; y: 3; width: 12; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2); ctx.lineTo(6.0, 2.4); ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8); ctx.lineTo(6.0, 11.6); ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 193; y: 10; height: 16
        text: "in node"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Node popup
    Rectangle {
        x: 238.5; y: 8; width: 207; height: 20; radius: 5
        color: root.btnFill
        Text {
            x: 8; y: 0; width: parent.width - 24; height: parent.height
            text: root.nodeName
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
        Canvas {
            id: pop2Chev
            x: parent.width - 16; y: 3; width: 12; height: 14
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2); ctx.lineTo(6.0, 2.4); ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8); ctx.lineTo(6.0, 11.6); ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
        }
    }

    // Circular refresh / status button
    Rectangle {
        x: 452.5; y: 7; width: 20; height: 20; radius: 10
        color: root.btnFill
        MouseArea { anchors.fill: parent; onClicked: root.refreshClicked() }
    }

    // Top full-width hairline
    Rectangle { x: 0; y: 37.5; width: 650; height: 1; color: root.divColor }

    // Left sidebar search field pill
    Rectangle {
        x: 7; y: 46; width: 180; height: 26; radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: dirSearchGlyph
            x: 8; y: 6; width: 14; height: 14
            property color ink: root.placeholderInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.moveTo(8.8, 8.8); ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
        }

        Text {
            x: 26; y: 0; height: parent.height
            text: "Search"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.placeholderInk
            verticalAlignment: Text.AlignVCenter
            visible: root.searchQuery === ""
            renderType: Text.NativeRendering
        }

        TextInput {
            x: 26; y: 0; width: parent.width - 34; height: parent.height
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            renderType: Text.NativeRendering
        }
    }

    // Left sidebar divider under search field
    Rectangle { x: 0; y: 78.5; width: 194; height: 1; color: root.divColor }

    // Left sidebar record list well (#ffffff in Light, #1e1e1e in Dark)
    Rectangle {
        x: 0; y: 80; width: 194; height: 383.5
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    // Bottom full-width hairline (left well bottom seam 0.5pt #404040/#e8e8e8 at y=463.5)
    Rectangle { x: 0; y: 463.5; width: 650; height: 1; color: root.divColor }
    Rectangle { x: 0; y: 463.5; width: 194; height: 0.5; color: root.dark ? "#404040" : "#e8e8e8" }

    // Bottom-left + | - segmented button
    Rectangle {
        x: 8; y: 469; width: 48; height: 24; radius: 7
        color: root.btnFill

        Canvas {
            id: segGlyphs
            anchors.fill: parent
            property color divInk: root.segDiv
            property color glyphInk: root.segGlyphInk
            onDivInkChanged: requestPaint()
            onGlyphInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = divInk
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(24.5, 5.0); ctx.lineTo(24.5, 19.0)
                ctx.stroke()

                ctx.strokeStyle = glyphInk
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                // Plus
                ctx.beginPath()
                ctx.moveTo(7.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.moveTo(12.0, 7.5); ctx.lineTo(12.0, 16.5)
                ctx.stroke()
                // Minus
                ctx.beginPath()
                ctx.moveTo(31.5, 12.0); ctx.lineTo(40.5, 12.0)
                ctx.stroke()
            }
        }

        MouseArea { x: 0; y: 0; width: 24; height: 24; onClicked: root.addClicked() }
        MouseArea { x: 24; y: 0; width: 24; height: 24; onClicked: root.removeClicked() }
    }

    // Revert button
    Rectangle {
        x: 472; y: 473; width: 75; height: 20; radius: 5
        color: root.dirty ? root.btnFill : root.color
        border.width: root.dirty ? 0 : 1
        border.color: root.disBorder
        Text {
            anchors.centerIn: parent
            text: "Revert"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dirty ? root.ctrlInk : root.disInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; enabled: root.dirty; onClicked: root.revertClicked() }
    }

    // Save button
    Rectangle {
        x: 555; y: 473; width: 75; height: 20; radius: 5
        color: root.dirty ? root.btnFill : root.color
        border.width: root.dirty ? 0 : 1
        border.color: root.disBorder
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dirty ? root.ctrlInk : root.disInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; enabled: root.dirty; onClicked: root.saveClicked() }
    }
}

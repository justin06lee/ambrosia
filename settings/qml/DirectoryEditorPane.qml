// DirectoryEditorPane.qml — macOS 26 Directory Utility Directory Editor pane
// Nib: DirectoryEditorView.framework/DirectoryEditorView-view-650x500 (650x500)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 650
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string recordType: ""
    property string nodeName: ""
    property string searchQuery: ""
    property bool dirty: false
    signal refreshClicked()
    signal addClicked()
    signal removeClicked()
    signal revertClicked()
    signal saveClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color divColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color placeholderInk: Theme.dark ? "#8e8e93" : "#86868b"
    readonly property color disBorder: Theme.dark ? "#292929" : "#e9e9e9"
    readonly property color disInk: Theme.dark ? "#808080" : "#999999"
    readonly property color segDiv: Theme.dark ? "#525252" : "#c6c6c6"

    // Top bar
    Text {
        x: 8; y: 10; height: 16
        text: "Viewing"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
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
        }
        Canvas {
            id: pop1Chev
            x: parent.width - 16; y: 3; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2); ctx.lineTo(6.0, 2.4); ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8); ctx.lineTo(6.0, 11.6); ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { pop1Chev.requestPaint() } }
        }
    }

    Text {
        x: 193; y: 10; height: 16
        text: "in node"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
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
        }
        Canvas {
            id: pop2Chev
            x: parent.width - 16; y: 3; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2); ctx.lineTo(6.0, 2.4); ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8); ctx.lineTo(6.0, 11.6); ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { pop2Chev.requestPaint() } }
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
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.placeholderInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.8, 5.8, 4.1, 0, Math.PI * 2)
                ctx.moveTo(8.8, 8.8); ctx.lineTo(12.2, 12.2)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { dirSearchGlyph.requestPaint() } }
        }

        Text {
            x: 26; y: 0; height: parent.height
            text: "Search"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.placeholderInk
            verticalAlignment: Text.AlignVCenter
            visible: root.searchQuery === ""
        }

        TextInput {
            x: 26; y: 0; width: parent.width - 34; height: parent.height
            text: root.searchQuery
            onTextChanged: root.searchQuery = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Left sidebar divider under search field
    Rectangle { x: 0; y: 78.5; width: 194; height: 1; color: root.divColor }

    // Left sidebar record list well (#ffffff in Light, #1e1e1e in Dark)
    Rectangle {
        x: 0; y: 80; width: 194; height: 383.5
        color: Theme.dark ? "#1e1e1e" : "#ffffff"
    }

    // Bottom full-width hairline
    Rectangle { x: 0; y: 463.5; width: 650; height: 1; color: root.divColor }

    // Bottom-left + | - segmented button
    Rectangle {
        x: 8; y: 469; width: 48; height: 24; radius: 6
        color: root.btnFill

        Canvas {
            id: segGlyphs
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.segDiv
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(24.0, 5.0); ctx.lineTo(24.0, 19.0)
                ctx.stroke()

                ctx.strokeStyle = root.disInk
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
            Connections { target: Theme; function onDarkChanged() { segGlyphs.requestPaint() } }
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
            color: root.dirty ? root.ctrlInk : root.disInk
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
            color: root.dirty ? root.ctrlInk : root.disInk
        }
        MouseArea { anchors.fill: parent; enabled: root.dirty; onClicked: root.saveClicked() }
    }
}

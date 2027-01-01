import QtQuick
import Ambrosia

// Mail Spotlight-style Open Mailbox Quickly search bar, pixel-matched to
// macOS 27.3 Mail's OpenQuicklyWindowController.nib (480×42 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 480
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#282828" : "#f0f0f0"

    property bool dark: Theme.dark
    property string queryText: ""
    onQueryTextChanged: if (queryInput.text !== queryText) queryInput.text = queryText
    property string placeholderText: qsTr("Open Mailbox Quickly")
    function focusInput() {
        queryInput.forceActiveFocus();
        queryInput.selectAll();
    }

    signal accepted(string query)
    signal cancelled()
    signal moveDelta(int delta)

    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#424242" : "#d2d2d2"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color phInk: dark ? "#9e9e9e" : "#848484"

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 6; anchors.right: parent.right; anchors.rightMargin: 6; y: 6; height: 30; radius: 15
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        // Magnifying glass glyph
        Canvas {
            anchors.left: parent.left; anchors.leftMargin: 9; y: 7; width: 16; height: 16
            property color strokeCol: root.phInk
            onStrokeColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = strokeCol
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.6, 6.6, 4.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(10.0, 10.0)
                ctx.lineTo(13.6, 13.6)
                ctx.stroke()
            }
        }

        TextInput {
            id: queryInput
            objectName: "openMailboxQuicklyInput"
            anchors.left: parent.left; anchors.leftMargin: 29.5; anchors.right: parent.right; anchors.rightMargin: 14.5; y: -0.5; height: parent.height
            text: root.queryText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.variableAxes: ({ opsz: 17 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextChanged: root.queryText = text
            onAccepted: root.accepted(text)
            Keys.onEscapePressed: (e) => { if (inputMethodComposing) { e.accepted = false; return; } root.cancelled(); e.accepted = true; }
            Keys.onUpPressed: (e) => { root.moveDelta(-1); e.accepted = true; }
            Keys.onDownPressed: (e) => { root.moveDelta(1); e.accepted = true; }
        }

        Text {
            visible: root.queryText.length === 0
            anchors.left: parent.left; anchors.leftMargin: 29.5; anchors.right: parent.right; anchors.rightMargin: 14.5; y: -0.5; height: parent.height
            text: root.placeholderText
            color: root.phInk
            font.family: Theme.uiFont
            font.pixelSize: 17
            font.variableAxes: ({ opsz: 17 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
    }
}

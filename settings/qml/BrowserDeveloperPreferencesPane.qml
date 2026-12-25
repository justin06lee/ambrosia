// macOS 27.3 Safari Developer Preferences pane (DeveloperPreferences-view-626x296).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 626
    implicitHeight: 296
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool allowRemoteAutomation: false
    property bool allowJsSmartSearch: false
    property bool allowJsAppleEvents: false
    property bool disableSiteQuirks: false
    property bool disableLocalFileRestrictions: false
    property bool disableCrossOriginRestrictions: false
    property bool enableItpDebug: false
    property bool enablePcmDebug: false
    property bool allowUnsignedExtensions: false
    signal helpClicked()

    // Right-aligned category labels ending at x=185
    Repeater {
        model: [
            { text: "Automation:",    y: 20 },
            { text: "Compatibility:", y: 102 },
            { text: "Security:",      y: 140 },
            { text: "Privacy:",       y: 200 },
            { text: "Extensions:",    y: 260 }
        ]

        Text {
            x: 20
            y: modelData.y
            width: 165
            horizontalAlignment: Text.AlignRight
            text: modelData.text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }
    }

    component DevCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 194.5
        height: 16
        width: 22 + lbl.implicitWidth

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: parent.checked
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.4)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chkCanvas.requestPaint() }
                }
            }
        }

        Text {
            id: lbl
            x: 22
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dddddd" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    DevCheck { y: 20;  label: "Allow remote automation"; checked: root.allowRemoteAutomation; onToggled: root.allowRemoteAutomation = !root.allowRemoteAutomation }
    DevCheck { y: 42;  label: "Allow JavaScript from Smart Search field"; checked: root.allowJsSmartSearch; onToggled: root.allowJsSmartSearch = !root.allowJsSmartSearch }
    DevCheck { y: 64;  label: "Allow JavaScript from Apple Events"; checked: root.allowJsAppleEvents; onToggled: root.allowJsAppleEvents = !root.allowJsAppleEvents }
    DevCheck { y: 102; label: "Disable site-specific quirks"; checked: root.disableSiteQuirks; onToggled: root.disableSiteQuirks = !root.disableSiteQuirks }
    DevCheck { y: 140; label: "Disable local file restrictions"; checked: root.disableLocalFileRestrictions; onToggled: root.disableLocalFileRestrictions = !root.disableLocalFileRestrictions }
    DevCheck { y: 162; label: "Disable cross-origin restrictions"; checked: root.disableCrossOriginRestrictions; onToggled: root.disableCrossOriginRestrictions = !root.disableCrossOriginRestrictions }
    DevCheck { y: 200; label: "Enable Intelligent Tracking Prevention debug mode"; checked: root.enableItpDebug; onToggled: root.enableItpDebug = !root.enableItpDebug }
    DevCheck { y: 222; label: "Enable Private Click Measurement debug mode"; checked: root.enablePcmDebug; onToggled: root.enablePcmDebug = !root.enablePcmDebug }
    DevCheck { y: 260; label: "Allow unsigned extensions"; checked: root.allowUnsignedExtensions; onToggled: root.allowUnsignedExtensions = !root.allowUnsignedExtensions }

    // Circular ? help button: x=582..606 (24x24), y=252..276, r=12
    Rectangle {
        x: 582
        y: 252
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed
            ? (root.dark ? "#404040" : "#d4d4d4")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            color: root.dark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }
}

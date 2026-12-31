import QtQuick
import Ambrosia

// Shared macOS Customize Toolbar sheet, pixel-matched to macOS 27.3 Golden Gate
// AppKit.framework NSToolbarConfigPanel (615×350 pt default, responsive width/height).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
    implicitWidth: 615
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    radius: 0
    color: dark ? "#2a2a2a" : "#ffffff"

    property string palettePrompt: qsTr("Drag your favorite items into the toolbar...")
    property string defaultSetPrompt: qsTr("... or drag the default set into the toolbar.")
    property string displayMode: "Icon Only"
    property bool smallSize: false
    property bool showSmallSizeOption: false

    signal doneClicked()

    readonly property color labelInk: dark ? "#e8e8e8" : "#262626"
    readonly property color ctrlFill: dark ? "#3d3d3d" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4c4c" : "#dedede"
    readonly property color ctrlInk: dark ? "#e8e8e8" : "#262626"
    readonly property color boxFill: dark ? "#333333" : "#f7f7f7"
    readonly property color dividerColor: Theme.increaseContrast ? (dark ? "#7a7878" : "#8c8c8c") : (dark ? "#484848" : "#e5e5e5")
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"
    readonly property var displayModes: [
        { value: "Icon Only", text: qsTr("Icon Only") },
        { value: "Icon and Text", text: qsTr("Icon and Text") },
        { value: "Text Only", text: qsTr("Text Only") },
    ]

    Keys.onEscapePressed: if (!modeBtn.menuOpen) root.doneClicked()
    Keys.onReturnPressed: if (!modeBtn.menuOpen) root.doneClicked()
    Keys.onEnterPressed: if (!modeBtn.menuOpen) root.doneClicked()
    Keys.onPressed: event => {
        if (!modeBtn.menuOpen && (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
            root.doneClicked();
            event.accepted = true;
        }
    }
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls ? (Theme.accentName === "blue" ? (dark ? "#127eff" : "#0078fa") : Theme.accent.bg) : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Text {
        x: 28; y: 17; width: root.width - 56; height: 16
        text: root.palettePrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 500
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 28; y: root.height - 187; width: root.width - 56; height: 16
        text: root.defaultSetPrompt
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 500
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Default toolbar set well (28 pt inset, 78 pt tall, 16 pt above divider)
    Rectangle {
        x: 28; y: root.height - 155; width: root.width - 56; height: 78; radius: 10
        color: root.boxFill
    }

    // Divider (17 pt above bottom controls)
    Rectangle {
        x: 28; y: root.height - 61.5; width: root.width - 56; height: 1
        color: root.dividerColor
    }

    Text {
        x: 28; y: root.height - 39.5; width: 37.5; height: 16
        text: qsTr("Show")
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: 500
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: ({ "opsz": 13 })
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    PopupButton {
        id: modeBtn
        objectName: "customizeToolbarModePopup"
        x: 69; y: root.height - 44; width: 128.5; height: 24; radius: 6
        dark: root.dark
        fillColor: root.ctrlFill
        pressedColor: root.ctrlPressed
        inkColor: root.ctrlInk
        fontWeight: 500
        accessibleLabel: "Show"
        items: root.displayModes
        current: root.displayMode
        onChosen: (v) => root.displayMode = String(v || "Icon Only")
    }

    Item {
        id: smallSizeRow
        visible: root.showSmallSizeOption
        x: 206; y: root.height - 40; width: 120; height: 16
        activeFocusOnTab: visible
        Accessible.role: Accessible.CheckBox
        Accessible.name: "Use small size"
        Accessible.checked: root.smallSize
        Keys.onSpacePressed: event => { root.smallSize = !root.smallSize; event.accepted = true; }
        Keys.onReturnPressed: event => { root.smallSize = !root.smallSize; event.accepted = true; }
        Keys.onEnterPressed: event => { root.smallSize = !root.smallSize; event.accepted = true; }

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.smallSize ? root.checkOnFill : root.checkOffFill
            Rectangle {
                visible: smallSizeRow.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: 7.5
                color: "transparent"
                border.width: 2.5
                border.color: root.focusRing
            }
            Canvas {
                visible: root.smallSize
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: qsTr("Use small size")
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.smallSize = !root.smallSize }
    }

    // Primary Done button (72×24, 28 pt from right, 20 pt from bottom)
    Rectangle {
        id: doneBtn
        anchors.right: parent.right
        anchors.rightMargin: 27.5
        y: root.height - 44; width: 72; height: 24; radius: 6
        color: root.activeControls
            ? (doneMa.pressed ? Theme.accent.pressed : Theme.accent.bg)
            : (doneMa.pressed ? root.ctrlPressed : root.ctrlFill)
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: root.a11yRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Done"
        Keys.onSpacePressed: event => { root.doneClicked(); event.accepted = true; }
        Keys.onReturnPressed: event => { root.doneClicked(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.doneClicked(); event.accepted = true; }
        Rectangle {
            visible: doneBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: doneBtn.radius + 3
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }
        Text {
            anchors.centerIn: parent
            text: qsTr("Done")
            color: root.activeControls ? "#ffffff" : root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 600
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { id: doneMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }

    FocusTrap {
        active: root.visible
        paused: modeBtn.menuOpen
        target: root
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: root.visible && !modeBtn.menuOpen
        onActivated: root.doneClicked()
    }
}

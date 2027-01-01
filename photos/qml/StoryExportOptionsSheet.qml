import QtQuick
import QtQuick.Effects
import Ambrosia

// Memory / Story video export options accessory, pixel-matched to macOS 27.3 Photos'
// IPXStoryExportOptionsViewController.nib (369×110 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 369
    implicitHeight: matchNib ? 110 : 154
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property alias accessoryItem: accessory

    property string selectedOrientation: "Standard Definition (480p)"
    property var orientationOptions: [
        "Standard Definition (480p)",
        "High Definition (720p)",
        "High Definition (1080p)"
    ]
    property string selectedAspect: "Standard Definition (480p)"
    property var aspectOptions: [
        "Standard Definition (480p)",
        "High Definition (720p)",
        "High Definition (1080p)"
    ]
    property var onExport: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#444343" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function open(cb) {
        selectedOrientation = orientationOptions[0];
        selectedAspect = aspectOptions[0];
        onExport = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onExport = null;
    }

    function submit() {
        const cb = onExport;
        const cfg = { orientation: selectedOrientation, aspect: selectedAspect };
        dismiss();
        if (cb)
            cb(cfg);
    }

    visible: false
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    property int _openPopups: 0
    component PopUp: PopupButton {
        id: pop
        property string value: ""
        property var options: []
        signal picked(string v)

        width: 252
        height: 24
        radius: 6
        dark: sheet.dark
        fillColor: sheet.ctrlFill
        pressedColor: sheet.ctrlPressed
        inkColor: sheet.btnInk
        items: pop.options
        current: pop.value
        onChosen: (v) => pop.picked(String(v || pop.value))
        onMenuOpenChanged: sheet._openPopups += menuOpen ? 1 : -1
    }

    Rectangle {
        id: card
        width: 369
        height: sheet.matchNib ? 110 : 154
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        Rectangle {
            id: accessory
            width: 369
            height: 110
            color: sheet.ground

            // Row 1: Orientation (lbl 20, 27, 71.5×16; popup 97, 26.5, 252×24)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 27
                width: 71.5
                height: 16
                text: qsTr("Orientation:")
                textFormat: Text.PlainText
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            PopUp {
                anchors.left: parent.left
                anchors.leftMargin: 97
                y: 26.5
                value: sheet.selectedOrientation
                options: sheet.orientationOptions
                onPicked: v => sheet.selectedOrientation = v
            }

            // Row 2: Aspect (lbl 20, 60, 71.5×16; popup 97, 59.5, 252×24)
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 60
                width: 71.5
                height: 16
                text: qsTr("Aspect:")
                textFormat: Text.PlainText
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                renderType: Text.NativeRendering
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }

            PopUp {
                anchors.left: parent.left
                anchors.leftMargin: 97
                y: 59.5
                value: sheet.selectedAspect
                options: sheet.aspectOptions
                onPicked: v => sheet.selectedAspect = v
            }
        }

        // Modal action buttons
        Item {
            y: 110
            width: 369
            height: 44
            visible: !sheet.matchNib

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 205
                y: 6
                width: 66
                height: 24
                radius: 7
                color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Cancel")
                    color: sheet.btnInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: cancelArea
                    anchors.fill: parent
                    onClicked: sheet.dismiss()
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 281
                y: 6
                width: 68
                height: 24
                radius: 7
                color: expArea.pressed ? Qt.darker(sheet.accentBlue, 1.12) : sheet.accentBlue

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Export")
                    color: "#ffffff"
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    font.variableAxes: ({ "opsz": 13 })
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: expArea
                    anchors.fill: parent
                    onClicked: sheet.submit()
                }
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet._openPopups > 0
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) dismiss(); }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (sheet._openPopups === 0) submit(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib && sheet._openPopups === 0
        onActivated: sheet.dismiss()
    }

}

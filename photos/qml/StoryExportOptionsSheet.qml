import QtQuick
import QtQuick.Effects
import Ambrosia

// Memory / Story video export options accessory, pixel-matched to macOS 27.3 Photos'
// IPXStoryExportOptionsViewController.nib (369×110 pt).
Item {
    id: sheet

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

    component PopUp: Rectangle {
        id: pop
        property string value: ""
        property var options: []
        signal picked(string v)

        width: 252
        height: 24
        radius: 6
        color: popArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

        Text {
            x: 12
            y: 0.5
            width: parent.width - 30
            height: parent.height
            text: pop.value
            color: sheet.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20
            y: 4.5
            width: 12
            height: 15
            property color ink: sheet.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.strokeStyle = ink;
                c.lineWidth = 1.45;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(2.8, 6.0);
                c.lineTo(6.0, 2.8);
                c.lineTo(9.2, 6.0);
                c.moveTo(2.8, 9.4);
                c.lineTo(6.0, 12.6);
                c.lineTo(9.2, 9.4);
                c.stroke();
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                if (!pop.options || pop.options.length === 0)
                    return;
                const idx = pop.options.indexOf(pop.value);
                pop.picked(pop.options[(idx + 1) % pop.options.length]);
            }
        }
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
                x: 20
                y: 27
                width: 71.5
                height: 16
                text: "Orientation:"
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
                x: 97
                y: 26.5
                value: sheet.selectedOrientation
                options: sheet.orientationOptions
                onPicked: v => sheet.selectedOrientation = v
            }

            // Row 2: Aspect (lbl 20, 60, 71.5×16; popup 97, 59.5, 252×24)
            Text {
                x: 20
                y: 60
                width: 71.5
                height: 16
                text: "Aspect:"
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
                x: 97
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
                x: 205
                y: 6
                width: 66
                height: 24
                radius: 7
                color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: "Cancel"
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
                x: 281
                y: 6
                width: 68
                height: 24
                radius: 7
                color: expArea.pressed ? Qt.darker(sheet.accentBlue, 1.12) : sheet.accentBlue

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: "Export"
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

    Keys.onEscapePressed: dismiss()
    Keys.onReturnPressed: submit()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}

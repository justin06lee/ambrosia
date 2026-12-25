import QtQuick
import Ambrosia

// Terminal.app Find panel (TTFindPanel, 483x112).
// Pixel-matched against macOS 27.3 Terminal.app (TTFindPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 483
    implicitHeight: 112
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string queryText: ""
    property bool ignoreCase: true
    property bool wrapAround: true
    property bool notFound: false

    signal previousClicked()
    signal nextClicked()
    signal historyMenuClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboPillFill: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboChevron: dark ? "#e5e5e5" : "#303030"
    readonly property color checkFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkActiveFill: activeControls ? "#007aff" : (dark ? "#434141" : "#dbdbdb")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 18
        y: 22
        width: 34
        horizontalAlignment: Text.AlignRight
        text: "Find:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    // Find NSComboBox (outer bezel 57, 17, 407x26)
    Rectangle {
        x: 57
        y: 17
        width: 407
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            x: 6
            y: 1
            width: 368
            height: 24
            verticalAlignment: TextInput.AlignVCenter
            text: root.queryText
            onTextEdited: root.queryText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }

        // Inner chevron pill (abs 435.5, 21, 23.5x17.5 -> local 378.5, 4)
        Rectangle {
            x: 378.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.comboPillFill

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.comboChevron;
                    ctx.lineWidth = 1.75;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(8.5, 7.0);
                    ctx.lineTo(11.75, 10.5);
                    ctx.lineTo(15.0, 7.0);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
            MouseArea { anchors.fill: parent; onClicked: root.historyMenuClicked() }
        }
    }

    // Ignore Case checkbox (58, 48)
    Item {
        x: 58
        y: 48
        width: 96
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.ignoreCase ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.ignoreCase
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.checkGlyph;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.4);
                    ctx.lineTo(12.2, 4.6);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Ignore Case"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.ignoreCase = !root.ignoreCase }
    }

    // Wrap Around checkbox (160.5, 48)
    Item {
        x: 160.5
        y: 48
        width: 105
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.wrapAround ? root.checkActiveFill : root.checkFill

            Canvas {
                visible: root.wrapAround
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = root.checkGlyph;
                    ctx.lineWidth = 1.9;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.4);
                    ctx.lineTo(12.2, 4.6);
                    ctx.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
        Text {
            x: 22
            y: 0
            text: "Wrap Around"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.wrapAround = !root.wrapAround }
    }

    Text {
        visible: root.notFound
        x: 58
        y: 72
        text: "Not found"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    // Previous (298, 68, 76.5x24)
    Rectangle {
        x: 298
        y: 68
        width: 76.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Previous"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.previousClicked() }
    }

    // Next (386.5, 68, 76.5x24)
    Rectangle {
        x: 386.5
        y: 68
        width: 76.5
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Next"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.nextClicked() }
    }
}

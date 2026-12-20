import QtQuick
import Ambrosia

// Quartz Composer Patch Renderer inspector (QCPatchRendererUI-view-300x469, 300x469pt).
// Measured against macOS 27.3 Golden Gate QuartzComposer QCPatchRendererUI in Dark and Light modes.
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 469
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property int executionModeIndex: 0
    readonly property var executionModes: ["Consumer", "Provider", "Processor"]
    property bool hasTimebase: false
    property var inputPorts: []
    property var outputPorts: []
    property int inputTypeIndex: 7
    property int outputTypeIndex: 7
    readonly property var portTypes: ["Boolean", "Index", "Number", "Color", "String", "Image", "Structure", "Mesh"]
    property string inputKeyDraft: ""
    property string outputKeyDraft: ""
    property string protocolTitle: "Autoconfigure From Protocol"

    signal autoconfigureFromFileRequested()
    signal autoconfigureFromProtocolRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color primaryText: dark ? "#ffffff" : "#000000"
    readonly property color checkText: dark ? "#e6e6e6" : "#1f1f1f"
    readonly property color checkUnchecked: dark ? "#484747" : "#e5e5e5"
    readonly property color checkChecked: dark ? "#525151" : "#d2d2d2"
    readonly property color checkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color popupFill: dark ? "#424141" : "#e9e9e9"
    readonly property color popupText: dark ? "#e6e6e6" : "#1f1f1f"
    readonly property color bottomPopupFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color bottomPopupText: dark ? "#e6e6e6" : "#1f1f1f"
    readonly property color inlineBtnFill: dark ? "#343232" : "#f5f5f5"
    readonly property color inlineBtnText: dark ? "#e6e6e6" : "#1f1f1f"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellStripe: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrRule: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#343434" : "#ffffff"
    readonly property color hdrDiv: dark ? "#414141" : "#e5e5e5"
    readonly property color hdrText: dark ? "#ffffff" : "#272727"
    readonly property color segBorder: dark ? "#6d6c6c" : "#b4b4b4"
    readonly property color segMidDiv: dark ? "#959494" : "#b4b4b4"
    readonly property color segGlyph: dark ? "#fbfbfb" : "#1a1a1a"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component DoubleChevron: Canvas {
        id: dChev
        width: 8
        height: 12
        property color strokeColor: root.popupText
        onStrokeColorChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = strokeColor;
            ctx.lineWidth = 1.25;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(1.5, 4.5);
            ctx.lineTo(4.0, 2.0);
            ctx.lineTo(6.5, 4.5);
            ctx.moveTo(1.5, 7.5);
            ctx.lineTo(4.0, 10.0);
            ctx.lineTo(6.5, 7.5);
            ctx.stroke();
        }
    }

    component PortTableCard: Item {
        id: pCard
        property string heading: ""
        property var ports: []
        property int typeIndex: 7
        property string keyDraft: ""
        signal addRequested()
        signal removeRequested()
        signal cycleTypeRequested()
        signal draftEdited(string txt)

        x: 17
        width: 266
        height: 147

        Text {
            x: 11
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: pCard.heading
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        Rectangle {
            x: 0
            y: 12
            width: 266
            height: 135
            radius: 10
            color: root.cardFill

            // Striped table well (x=32, y=+11 -> 117 / 268)
            Rectangle {
                x: 15
                y: 11
                width: 232
                height: 81
                color: root.wellFill
                border.width: 1
                border.color: root.wellBorder
                clip: true

                // Header labels
                Text {
                    x: 10
                    y: 7
                    height: 14
                    verticalAlignment: Text.AlignVCenter
                    text: "Key"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.hdrText
                }
                Rectangle {
                    x: 159
                    y: 7.5
                    width: 1
                    height: 15
                    color: root.hdrDiv
                }
                Text {
                    x: 168
                    y: 7
                    height: 14
                    verticalAlignment: Text.AlignVCenter
                    text: "Type"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.hdrText
                }
                Rectangle {
                    x: 228
                    y: 7.5
                    width: 1
                    height: 15
                    color: root.hdrDiv
                }

                // Header bottom rule
                Rectangle {
                    x: 1
                    y: 28
                    width: 230
                    height: 1
                    color: root.hdrRule
                }
                Rectangle {
                    x: 1
                    y: 29
                    width: 230
                    height: 0.5
                    color: root.hdrSubRule
                    visible: root.dark
                }

                // Alternating row stripes (y=29.5..80 -> rows at +45..61 and +77..80)
                Rectangle {
                    x: 1
                    y: 45
                    width: 230
                    height: 16
                    color: root.wellStripe
                }
                Rectangle {
                    x: 1
                    y: 77
                    width: 230
                    height: 3
                    color: root.wellStripe
                }
            }

            // Square +/- buttons (x=32..67 -> local x=15, y=102, 35x16)
            Item {
                x: 15
                y: 102
                width: 35
                height: 16

                Canvas {
                    id: pmGrad
                    anchors.fill: parent
                    property bool isDark: root.dark
                    onIsDarkChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        if (isDark) {
                            ctx.fillStyle = "#555454"; ctx.fillRect(1, 1, width - 2, 2);
                            ctx.fillStyle = "#545454"; ctx.fillRect(1, 3, width - 2, 2);
                            ctx.fillStyle = "#525252"; ctx.fillRect(1, 5, width - 2, 1);
                            ctx.fillStyle = "#525151"; ctx.fillRect(1, 6, width - 2, 2);
                            ctx.fillStyle = "#515050"; ctx.fillRect(1, 8, width - 2, 1.5);
                            ctx.fillStyle = "#504f4f"; ctx.fillRect(1, 9.5, width - 2, 0.5);
                            ctx.fillStyle = "#4f4e4e"; ctx.fillRect(1, 10, width - 2, 2.5);
                            ctx.fillStyle = "#4e4d4d"; ctx.fillRect(1, 12.5, width - 2, 2.5);
                        } else {
                            ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 1, width - 2, 2);
                            ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 3, width - 2, 3.5);
                            ctx.fillStyle = "#f8f8f8"; ctx.fillRect(1, 6.5, width - 2, 2);
                            ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 8.5, width - 2, 1.5);
                            ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 10, width - 2, 3);
                            ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 13, width - 2, 2);
                        }
                        // Outer 1pt border
                        ctx.fillStyle = isDark ? "#6d6c6c" : "#b4b4b4";
                        ctx.fillRect(0, 0, width, 1);
                        ctx.fillRect(0, height - 1, width, 1);
                        ctx.fillRect(0, 0, 1, height);
                        ctx.fillRect(width - 1, 0, 1, height);
                        // Center divider at x=17 (global x=49)
                        ctx.fillStyle = isDark ? "#959494" : "#b4b4b4";
                        ctx.fillRect(17, 1, 1, height - 2);
                        // + glyph centered at (9, 8)
                        ctx.fillStyle = isDark ? "#fbfbfb" : "#1a1a1a";
                        ctx.fillRect(5.5, 7.25, 7, 1.5);
                        ctx.fillRect(8.25, 4.5, 1.5, 7);
                        // - glyph centered at (26, 8)
                        ctx.fillRect(23.5, 7.25, 5, 1.5);
                    }
                }

                MouseArea {
                    x: 0; y: 0; width: 17; height: 16
                    onClicked: pCard.addRequested()
                }
                MouseArea {
                    x: 18; y: 0; width: 17; height: 16
                    onClicked: pCard.removeRequested()
                }
            }

            // Type popup (x=72 -> local x=55, y=101, 96x20, r=5)
            Rectangle {
                x: 55
                y: 101
                width: 96
                height: 20
                radius: 5
                color: root.popupFill

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.portTypes[pCard.typeIndex]
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.popupText
                }

                DoubleChevron {
                    x: parent.width - 14
                    anchors.verticalCenter: parent.verticalCenter
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: pCard.cycleTypeRequested()
                }
            }

            // Key text field (x=172 -> local x=155, y=99, 93x21, r=5)
            Rectangle {
                x: 155
                y: 99
                width: 93
                height: 21
                radius: 5
                color: root.fieldFill
                border.width: 1
                border.color: root.fieldBorder

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 5
                    anchors.rightMargin: 5
                    verticalAlignment: TextInput.AlignVCenter
                    text: pCard.keyDraft
                    onTextChanged: pCard.draftEdited(text)
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: root.primaryText
                    clip: true
                }
            }
        }
    }

    // Card 1: Execution Mode
    Text {
        x: 28
        y: 6
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Execution Mode"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 17
        y: 18
        width: 266
        height: 72
        radius: 10
        color: root.cardFill

        Rectangle {
            x: 13
            y: 12
            width: 236
            height: 20
            radius: 5
            color: root.popupFill

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.executionModes[root.executionModeIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.popupText
            }

            DoubleChevron {
                x: parent.width - 14
                anchors.verticalCenter: parent.verticalCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.executionModeIndex = (root.executionModeIndex + 1) % root.executionModes.length
            }
        }

        Rectangle {
            x: 13
            y: 39
            width: 14
            height: 14
            radius: 4
            color: root.hasTimebase ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: tbChk
                anchors.fill: parent
                visible: root.hasTimebase
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.7;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.8, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 31
            y: 39
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Has Timebase"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }

        MouseArea {
            x: 13; y: 37; width: 120; height: 18
            onClicked: root.hasTimebase = !root.hasTimebase
        }
    }

    // Card 2: Input Ports
    PortTableCard {
        y: 94
        heading: "Input Ports"
        ports: root.inputPorts
        typeIndex: root.inputTypeIndex
        keyDraft: root.inputKeyDraft
        onCycleTypeRequested: root.inputTypeIndex = (root.inputTypeIndex + 1) % root.portTypes.length
        onDraftEdited: function(txt) { root.inputKeyDraft = txt; }
    }

    // Card 3: Output Ports
    PortTableCard {
        y: 245
        heading: "Output Ports"
        ports: root.outputPorts
        typeIndex: root.outputTypeIndex
        keyDraft: root.outputKeyDraft
        onCycleTypeRequested: root.outputTypeIndex = (root.outputTypeIndex + 1) % root.portTypes.length
        onDraftEdited: function(txt) { root.outputKeyDraft = txt; }
    }

    // Autoconfigure From Composition File... inline recessed pill
    Rectangle {
        x: 22
        y: 408
        width: 256
        height: 14
        radius: 6
        color: root.inlineBtnFill

        Text {
            anchors.centerIn: parent
            text: "Autoconfigure From Composition File..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inlineBtnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.autoconfigureFromFileRequested()
        }
    }

    // Autoconfigure From Protocol pulldown
    Rectangle {
        x: 17
        y: 432
        width: 266
        height: 20
        radius: 5
        color: root.bottomPopupFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.protocolTitle
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.bottomPopupText
        }

        Canvas {
            id: protoChev
            x: parent.width - 15
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 8
            property color strokeColor: root.bottomPopupText
            onStrokeColorChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = strokeColor;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(1.5, 2.5);
                ctx.lineTo(4.0, 5.5);
                ctx.lineTo(6.5, 2.5);
                ctx.stroke();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.autoconfigureFromProtocolRequested()
        }
    }
}

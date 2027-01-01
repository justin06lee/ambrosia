import QtQuick
import QtQuick.Effects
import Ambrosia

// Unreadable Files import error sheet, pixel-matched to macOS 27.3 Photos'
// IPXImportErrorPanel.nib (639×485 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 639
    implicitHeight: 485
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property var items: [] // [{ filename, reason }]
    property bool showIcon: true

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bezelColor: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerDivColor: dark ? "#444444" : "#e5e5e5"
    readonly property color headerLineTop: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerLineBot: dark ? "#323232" : "#e8e8e8"
    readonly property color rowAlt: dark ? "#2d2d2d" : "#f5f5f5"

    function open(unreadableList) {
        items = unreadableList || [];
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 639
        height: 485
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            shadowScale: 1
        }

        // Folder icon (20, 20, 64×64 pt, hand-drawn macOS-style blue folder).
        Canvas {
            visible: sheet.showIcon
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                // Tab back
                ctx.fillStyle = "#56bcf7";
                ctx.beginPath();
                ctx.moveTo(4, 15);
                ctx.quadraticCurveTo(4, 10, 9, 10);
                ctx.lineTo(23, 10);
                ctx.quadraticCurveTo(26, 10, 29, 14);
                ctx.lineTo(55, 14);
                ctx.quadraticCurveTo(60, 14, 60, 19);
                ctx.lineTo(60, 52);
                ctx.quadraticCurveTo(60, 56, 55, 56);
                ctx.lineTo(9, 56);
                ctx.quadraticCurveTo(4, 56, 4, 52);
                ctx.closePath();
                ctx.fill();
                // Front plate
                const g = ctx.createLinearGradient(0, 18, 0, 56);
                g.addColorStop(0, "#6ad0ff");
                g.addColorStop(1, "#3baae9");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.roundedRect(4, 18, 56, 38, 4.5, 4.5);
                ctx.fill();
            }
        }

        // Heading ("Cannot Import Items", 107, 20.5, 506×16 pt, 13pt Bold).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 107
            y: 20.5
            width: 506
            height: 16
            text: qsTr("Cannot Import Items")
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Subtitle (107, 44.5, 512×28 pt, 11pt Regular).
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 107
            y: 44.5
            width: 516
            text: qsTr("Some items cannot be added to your Photo library because they may be an unrecognizable file format or the file may not contain valid data.")
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        // Table (107, 93, 512×328 pt).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 107
            y: 93
            width: 512
            height: 328
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.bezelColor

            Item {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 1
                width: parent.width - 2
                height: 27

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 9.5
                    y: 0.5
                    width: 230
                    height: 27
                    text: qsTr("File Name")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Normal
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.btnInk
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 243
                    y: 6
                    width: 1
                    height: 16
                    color: sheet.headerDivColor
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 249
                    y: 0.5
                    width: parent.width - 256
                    height: 27
                    text: qsTr("Reason")
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: Font.Normal
                    font.variableAxes: ({ opsz: 11 })
                    color: sheet.btnInk
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 28
                width: parent.width - 2
                height: 1
                color: sheet.headerLineTop
            }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 29
                width: parent.width - 2
                height: 0.5
                color: sheet.headerLineBot
            }

            ListView {
                anchors.left: parent.left
                anchors.leftMargin: 1
                y: 30
                width: parent.width - 2
                height: parent.height - 31
                model: sheet.items
                clip: true
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 17
                    color: index % 2 === 1 ? sheet.rowAlt : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        y: 0
                        width: 230
                        height: parent.height
                        text: modelData.filename || ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        color: sheet.labelInk
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 249
                        y: 0
                        width: parent.width - 256
                        height: parent.height
                        text: modelData.reason || ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ opsz: 11 })
                        color: sheet.labelInk
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        renderType: Text.NativeRendering
                    }
                }
            }
        }

        // OK primary button (539, 441, 80×24 pt, radius 7).
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 539
            y: 441
            width: 80
            height: 24
            radius: 7
            color: okArea.pressed ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed) : sheet.primaryFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}

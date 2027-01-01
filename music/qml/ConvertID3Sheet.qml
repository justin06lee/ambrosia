import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Convert ID3 Tags…, pixel-matched to macOS 27.3 Music's
// ConvertID3.nib (380×285 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card
    implicitWidth: 380
    implicitHeight: 285

    property bool convertVersion: false
    property string selectedVersion: "None"
    property bool translateChars: false
    property int translateMode: -1 // 0=ASCII->Latin-1, 1=Latin-1->ASCII, 2=Reverse Unicode
    property bool menuOpen: false

    readonly property var versionChoices: ["None", "---", "v1.0", "v1.1", "v2.2", "v2.3", "v2.4"]

    signal confirmed(bool convertVersion, string version, bool translateChars, int translateMode)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color primaryFill: activeControls ? "#017aff" : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : labelInk
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color captionInk: dark ? "#fbfbfb" : "#050505"

    function open() {
        convertVersion = false;
        selectedVersion = "None";
        translateChars = false;
        translateMode = -1;
        menuOpen = false;
        visible = true;
    }

    function dismiss() {
        menuOpen = false;
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    component CheckBoxRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        property real boxY: 0
        signal toggled()
        height: 18

        Rectangle {
            anchors.left: parent.left; y: cb.boxY; width: 16; height: 16; radius: 4.5
            color: cb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#ffffff";
                    ctx.lineWidth = 1.8;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.2, 8.2);
                    ctx.lineTo(6.9, 11.0);
                    ctx.lineTo(11.9, 5.2);
                    ctx.stroke();
                }
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 22
            anchors.right: parent.right; elide: Text.ElideRight
            y: cb.boxY + 0.5
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: cb.toggled()
        }
    }

    component RadioRow: Item {
        id: rb
        property bool checked: false
        property string label: ""
        signal picked()
        height: 18

        Rectangle {
            anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 8
            color: rb.checked ? sheet.checkChecked : sheet.checkUnchecked
            Rectangle {
                visible: rb.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: "#ffffff"
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16
            verticalAlignment: Text.AlignVCenter
            text: rb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: rb.picked()
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 380
        height: 285
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3f3d3d" : "#e5e5e5"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.menuOpen = false
        }

        // Row 1: ID3 tag version checkbox + popup
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 24; width: 120
            label: qsTr("ID3 tag version:")
            checked: sheet.convertVersion
            onToggled: sheet.convertVersion = !sheet.convertVersion
        }

        Rectangle {
            id: versionPop
            anchors.left: parent.left; anchors.leftMargin: 145.5; y: 20; width: 214.5; height: 24; radius: 7
            color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.left: parent.left; anchors.leftMargin: 12
                anchors.right: parent.right; anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
                elide: Text.ElideRight
                text: sheet.selectedVersion
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }

            // Up/down chevrons on trailing edge
            Canvas {
                anchors.right: parent.right; anchors.rightMargin: 8; y: 4.5; width: 12; height: 15
                property color chevInk: sheet.labelInk
                onChevInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = chevInk;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                    ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: popMa
                anchors.fill: parent
                onClicked: sheet.menuOpen = !sheet.menuOpen
            }
        }

        // Row 2: Translate text characters checkbox
        CheckBoxRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 52; width: 320
            label: qsTr("Translate text characters")
            checked: sheet.translateChars
            onToggled: {
                sheet.translateChars = !sheet.translateChars;
                if (sheet.translateChars && sheet.translateMode < 0) sheet.translateMode = 0;
            }
        }

        // Radio 1 + caption
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 36; y: 76; width: 310
            label: qsTr("ASCII to ISO Latin-1")
            checked: sheet.translateMode === 0
            onPicked: { sheet.translateChars = true; sheet.translateMode = 0; }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 55; y: 95.5; width: 315
            wrapMode: Text.WordWrap
            text: qsTr("Translates song information from other MP3 applications that do not support ISO Latin-1 characters.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.captionInk
            renderType: Text.NativeRendering
        }

        // Radio 2 + caption
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 36; y: 131; width: 310
            label: qsTr("ISO Latin-1 to ASCII")
            checked: sheet.translateMode === 1
            onPicked: { sheet.translateChars = true; sheet.translateMode = 1; }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 55; y: 150.5; width: 315
            wrapMode: Text.WordWrap
            text: qsTr("Translates song information for use with other MP3 applications that do not support ISO Latin-1 characters.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.captionInk
            renderType: Text.NativeRendering
        }

        // Radio 3 + caption
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 36; y: 186; width: 310
            label: qsTr("Reverse Unicode")
            checked: sheet.translateMode === 2
            onPicked: { sheet.translateChars = true; sheet.translateMode = 2; }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 55; y: 205.5; width: 315
            wrapMode: Text.WordWrap
            text: qsTr("Correct song information that may have been stored as Unicode in an incorrect format.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.captionInk
            renderType: Text.NativeRendering
        }

        // Bottom buttons: Cancel and OK
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 208; y: 241; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 290; y: 241; width: 70; height: 24; radius: 7
            color: okMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                onClicked: {
                    sheet.confirmed(sheet.convertVersion, sheet.selectedVersion, sheet.translateChars, sheet.translateMode);
                    sheet.dismiss();
                }
            }
        }

        // Dropdown menu overlay for ID3 tag version
        Rectangle {
            visible: sheet.menuOpen
            anchors.left: versionPop.left; y: versionPop.y + versionPop.height + 4
            width: versionPop.width
            height: menuCol.implicitHeight + 8
            radius: 8
            z: 20
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "#444444" : "#d8d8d8"

            Column {
                id: menuCol
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: parent.top; anchors.margins: 4
                Repeater {
                    model: sheet.versionChoices
                    delegate: Item {
                        required property string modelData
                        width: menuCol.width
                        height: modelData === "---" ? 9 : 22
                        Rectangle {
                            visible: modelData === "---"
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right
                            anchors.leftMargin: 8; anchors.rightMargin: 8
                            height: 1
                            color: Theme.dark ? "#3e3e3e" : "#e5e5e5"
                        }
                        Rectangle {
                            visible: modelData !== "---"
                            anchors.fill: parent; radius: 4
                            color: rowMa.containsMouse ? "#017aff" : "transparent"
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                                text: modelData === sheet.selectedVersion ? "✓" : ""
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: rowMa.containsMouse ? "#ffffff" : sheet.labelInk
                            }
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 24; anchors.right: parent.right; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                                text: modelData
                                font.family: Theme.uiFont; font.pixelSize: 13
                                color: rowMa.containsMouse ? "#ffffff" : sheet.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: rowMa
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    sheet.selectedVersion = modelData;
                                    if (modelData !== "None") sheet.convertVersion = true;
                                    sheet.menuOpen = false;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}

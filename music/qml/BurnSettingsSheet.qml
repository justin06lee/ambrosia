import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Burn Playlist to Disc…, pixel-matched to macOS 27.3 Music's
// BurnSettings.nib (544×330 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property bool showBurnerStatus: true
    property alias cardItem: card
    implicitWidth: 544
    implicitHeight: 330

    property string selectedSpeed: "1x"
    property int discFormat: -1 // 0=Audio CD, 1=MP3 CD, 2=Data CD or DVD
    property string gapBetweenSongs: "none"
    property bool useSoundCheck: false
    property bool includeCDText: false
    property string openMenu: "" // "" | "speed" | "gap"
    property bool helpOpen: false

    readonly property var speedChoices: ["1x", "2x", "4x", "6x", "8x", "12x", "16x", "20x", "24x", "---", "Maximum Possible"]
    readonly property var gapChoices: ["none", "1 second", "2 seconds", "3 seconds", "4 seconds", "5 seconds"]

    signal confirmed(string speed, int format, string gap, bool soundCheck, bool cdText)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color checkUnchecked: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkChecked: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color primaryFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color captionInk: dark ? "#fbfbfb" : "#050505"

    function open() {
        selectedSpeed = "Maximum Possible";
        discFormat = 0;
        gapBetweenSongs = "2 seconds";
        useSoundCheck = false;
        includeCDText = false;
        openMenu = "";
        helpOpen = false;
        visible = true;
    }

    function dismiss() {
        openMenu = "";
        helpOpen = false;
        visible = false;
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.openMenu !== "") sheet.openMenu = "";
            else if (sheet.helpOpen) sheet.helpOpen = false;
            else sheet.dismiss();
        }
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

    component PopUpControl: Rectangle {
        id: pop
        property string value: ""
        signal triggered()
        height: 24
        radius: 7
        color: popMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill

        Text {
            anchors.left: parent.left; anchors.leftMargin: 12
            anchors.right: parent.right; anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            elide: Text.ElideRight
            text: pop.value
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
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
        MouseArea { id: popMa; anchors.fill: parent; onClicked: pop.triggered() }
    }

    component RadioRow: Item {
        id: rb
        property bool checked: false
        property string label: ""
        signal picked()
        height: 16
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
        MouseArea { anchors.fill: parent; onClicked: rb.picked() }
    }

    component CheckRow: Item {
        id: cb
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        Rectangle {
            anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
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
                    ctx.moveTo(4.2, 8.2); ctx.lineTo(6.9, 11.0); ctx.lineTo(11.9, 5.2);
                    ctx.stroke();
                }
            }
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; elide: Text.ElideRight; y: 0.5; height: 16
            verticalAlignment: Text.AlignVCenter
            text: cb.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: cb.toggled() }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 544
        height: 330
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
            onPressed: { sheet.openMenu = ""; sheet.helpOpen = false; }
        }

        // Row 1: Disc Burner
        Text {
            anchors.left: parent.left; anchors.leftMargin: 10; y: 19.5; width: 150.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Disc Burner:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            visible: sheet.showBurnerStatus
            anchors.left: parent.left; anchors.leftMargin: 167; y: 19; width: 350; elide: Text.ElideRight
            text: qsTr("No optical disc burner found")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            color: Theme.dark ? "#98989d" : "#6e6e73"
            renderType: Text.NativeRendering
        }

        // Row 2: Preferred Speed
        Text {
            anchors.left: parent.left; anchors.leftMargin: 10; y: 51.5; width: 150.5; height: 24
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Preferred Speed:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        PopUpControl {
            id: speedPop
            anchors.left: parent.left; anchors.leftMargin: 167; y: 51; width: 160
            value: sheet.selectedSpeed
            onTriggered: sheet.openMenu = (sheet.openMenu === "speed" ? "" : "speed")
        }

        // Row 3: Disc Format + Audio CD
        Text {
            anchors.left: parent.left; anchors.leftMargin: 10; y: 90.5; width: 150.5; height: 16
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Disc Format:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 167; y: 90; width: 180
            label: qsTr("Audio CD")
            checked: sheet.discFormat === 0
            onPicked: sheet.discFormat = 0
        }

        // Audio CD sub-options: Gap Between Songs, Use Sound Check, Include CD Text
        Text {
            anchors.left: parent.left; anchors.leftMargin: 186; y: 104.5; width: 130; height: 24
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: qsTr("Gap Between Songs:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        PopUpControl {
            id: gapPop
            anchors.left: parent.left; anchors.leftMargin: 318; y: 104; width: 110.5
            value: sheet.gapBetweenSongs
            onTriggered: sheet.openMenu = (sheet.openMenu === "gap" ? "" : "gap")
        }
        CheckRow {
            anchors.left: parent.left; anchors.leftMargin: 187; y: 132; width: 240
            label: qsTr("Use Sound Check")
            checked: sheet.useSoundCheck
            onToggled: sheet.useSoundCheck = !sheet.useSoundCheck
        }
        CheckRow {
            anchors.left: parent.left; anchors.leftMargin: 187; y: 156; width: 240
            label: qsTr("Include CD Text")
            checked: sheet.includeCDText
            onToggled: sheet.includeCDText = !sheet.includeCDText
        }

        // MP3 CD & Data CD or DVD
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 167; y: 181; width: 180
            label: qsTr("MP3 CD")
            checked: sheet.discFormat === 1
            onPicked: sheet.discFormat = 1
        }
        RadioRow {
            anchors.left: parent.left; anchors.leftMargin: 167; y: 205; width: 220
            label: qsTr("Data CD or DVD")
            checked: sheet.discFormat === 2
            onPicked: sheet.discFormat = 2
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 186; y: 223.5; width: 248
            wrapMode: Text.WordWrap
            text: qsTr("Data discs include all files in the playlist. These discs may not play in some players.")
            font.family: Theme.uiFont; font.pixelSize: 10; font.weight: 400
            font.variableAxes: ({ opsz: 10 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 13
            color: sheet.captionInk
            renderType: Text.NativeRendering
        }

        // Full-width horizontal divider
        Rectangle { anchors.left: parent.left; y: 268.5; width: parent.width; height: 1; color: sheet.sepColor }

        // Bottom-left ? help button
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 286; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "?"
                font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; onClicked: sheet.helpOpen = !sheet.helpOpen }
        }

        // Bottom-right Cancel & Burn
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 384; y: 286; width: 66; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 458; y: 286; width: 66; height: 24; radius: 7
            color: burnMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Burn")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: burnMa
                anchors.fill: parent
                onClicked: {
                    sheet.confirmed(sheet.selectedSpeed, sheet.discFormat, sheet.gapBetweenSongs, sheet.useSoundCheck, sheet.includeCDText);
                    sheet.dismiss();
                }
            }
        }

        // Help popover
        Rectangle {
            visible: sheet.helpOpen
            anchors.left: parent.left; anchors.leftMargin: 20; y: 222; width: 280; height: 58; radius: 8; z: 25
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Text {
                anchors.fill: parent; anchors.margins: 10
                wrapMode: Text.WordWrap
                text: qsTr("Audio CDs play on standard CD players. MP3 CDs hold more songs for MP3-capable players. Data discs back up all files.")
                font.family: Theme.uiFont; font.pixelSize: 11
                color: sheet.labelInk
                renderType: Text.NativeRendering
            }
        }

        // Dropdown menu overlay for Preferred Speed / Gap Between Songs
        Rectangle {
            visible: sheet.openMenu !== ""
            anchors.left: sheet.openMenu === "speed" ? speedPop.left : gapPop.left
            y: sheet.openMenu === "speed" ? (speedPop.y + speedPop.height + 4) : (gapPop.y + gapPop.height + 4)
            width: sheet.openMenu === "speed" ? speedPop.width : gapPop.width
            height: popMenuCol.implicitHeight + 8
            radius: 8; z: 20
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"

            Column {
                id: popMenuCol
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: parent.top; anchors.margins: 4
                Repeater {
                    model: sheet.openMenu === "speed" ? sheet.speedChoices : sheet.gapChoices
                    delegate: Item {
                        required property string modelData
                        readonly property string cur: sheet.openMenu === "speed" ? sheet.selectedSpeed : sheet.gapBetweenSongs
                        width: popMenuCol.width
                        height: modelData === "---" ? 9 : 21
                        Rectangle {
                            visible: modelData === "---"
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right
                            anchors.leftMargin: 8; anchors.rightMargin: 8
                            height: 1; color: Theme.dark ? "#3e3e3e" : "#e5e5e5"
                        }
                        Rectangle {
                            visible: modelData !== "---"
                            anchors.fill: parent; radius: 4
                            color: itemMa.containsMouse ? "#017aff" : "transparent"
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter
                                text: modelData === cur ? "✓" : ""
                                font.family: Theme.uiFont; font.pixelSize: 11
                                color: itemMa.containsMouse ? "#ffffff" : sheet.labelInk
                            }
                            Text {
                                anchors.left: parent.left; anchors.leftMargin: 24; anchors.right: parent.right; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                                text: modelData
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: itemMa.containsMouse ? "#ffffff" : sheet.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: itemMa
                                anchors.fill: parent; hoverEnabled: true
                                onClicked: {
                                    if (sheet.openMenu === "speed") sheet.selectedSpeed = modelData;
                                    else sheet.gapBetweenSongs = modelData;
                                    sheet.openMenu = "";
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
        paused: sheet.openMenu !== "" || sheet.helpOpen
        target: card
    }
}

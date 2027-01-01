import QtQuick
import QtQuick.Effects
import Ambrosia

// File ▸ Organize Library…, pixel-matched to macOS 27.3 Music's
// OrganizeLibraryOptions.nib (460×232 pt sheet: Consolidate files checkbox +
// description, Reorganize / Upgrade to iTunes Media organization checkbox +
// description, Cancel and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card
    implicitWidth: 460
    implicitHeight: 225
    property bool consolidate: false
    property bool reorganize: false
    property string consolidateDesc: qsTr("Copy all media files used by your library into the Media folder. Original files will remain in their current locations.")
    property string reorganizeDesc: qsTr("Place music, movies, and other media into folders inside your Media folder.")
    signal confirmed(bool consolidateFiles, bool reorganizeFiles)

    readonly property bool canConfirm: consolidate || reorganize
    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color chkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color btnDisabled: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: dark ? "#6d6d6d" : "#c3c3c3"

    function open() {
        consolidate = false;
        reorganize = false;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        if (!canConfirm) return;
        const c = consolidate;
        const r = reorganize;
        visible = false;
        confirmed(c, r);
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

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 460
        height: 225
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
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        component CheckRow: Item {
            property string label: ""
            property bool checked: false
            signal toggled()
            width: 420; height: 16

            Rectangle {
                anchors.left: parent.left; y: 0; width: 16; height: 16; radius: 4.5
                color: parent.checked ? "#017aff" : sheet.chkFill
                Canvas {
                    visible: parent.parent.checked
                    anchors.fill: parent
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = "#ffffff";
                        ctx.lineWidth = 1.85;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(4.0, 8.2);
                        ctx.lineTo(6.8, 11.4);
                        ctx.lineTo(12.2, 4.6);
                        ctx.stroke();
                    }
                }
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: parent.label
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                onClicked: parent.toggled()
            }
        }

        // Consolidate files (x=20, y=13)
        CheckRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 13
            label: qsTr("Consolidate files")
            checked: sheet.consolidate
            onToggled: sheet.consolidate = !sheet.consolidate
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 39; y: 33.5; width: 400
            wrapMode: Text.WordWrap
            text: sheet.consolidateDesc
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Upgrade to iTunes Media organization (x=20, y=89)
        CheckRow {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 89
            label: qsTr("Upgrade to iTunes Media organization")
            checked: sheet.reorganize
            onToggled: sheet.reorganize = !sheet.reorganize
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 39; y: 113.5; width: 400
            wrapMode: Text.WordWrap
            text: sheet.reorganizeDesc
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Cancel button (x=288, y=181, w=70, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 288; y: 181; width: 70; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=370, y=181, w=70, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 370; y: 181; width: 70; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : (!sheet.canConfirm && !sheet.matchNib) ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: (sheet.activeControls && (sheet.canConfirm || sheet.matchNib)) ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: !sheet.activeControls ? sheet.bodyInk
                    : (sheet.canConfirm || sheet.matchNib) ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canConfirm
                onClicked: sheet.submit()
            }
        }
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}

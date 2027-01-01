import QtQuick
import QtQuick.Effects
import Ambrosia

// Delete RAID set progress sheet, pixel-matched to macOS 27.3 Disk Utility's
// SURAIDDeleteSheet.nib (480×177 pt collapsed, expandable Show Details log).
Item {
    id: sheet

    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string raidName: qsTr("Disk")
    property real progress: 0.0
    property bool showDetails: false
    property string detailsText: ""
    property var onCancel: null

    readonly property color ground: dark ? "#272727" : "#ffffff"
    readonly property color ctrlFill: dark ? "#3e3e3e" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4c4c4c" : "#dcdcdc"
    readonly property color accentBlue: "#017aff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color chevronInk: dark ? "#888888" : "#999999"

    function open(name, cb) {
        raidName = name || qsTr("Disk");
        progress = 0.0;
        showDetails = false;
        detailsText = qsTr("Preparing to delete RAID set “%1”…").arg(raidName);
        onCancel = cb || null;
        visible = true;
    }

    function dismiss() {
        const cb = onCancel;
        visible = false;
        onCancel = null;
        if (cb)
            cb();
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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

    Rectangle {
        id: card
        width: 480
        height: sheet.showDetails ? 297 : 177
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#e0e0e0"
        clip: true

        // 64×64 icon slot (20, 20) — empty in nib until bound at runtime
        DiskIcon {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20
            width: 64
            height: 64
            kind: "internal"
            visible: !sheet.matchNib
        }

        // Bold title: NSTextField x=90 (+2pt inset = 92), y_top=20, h=16
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 20
            width: 368
            height: 16
            text: qsTr("Deleting RAID set “%1”").arg(sheet.raidName)
            textFormat: Text.PlainText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (92, 70, 368×8, r=4, 0.5pt nested rim)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 92
            y: 70
            width: 368
            height: 8
            radius: 4
            color: sheet.dark ? "#474747" : "#e5e5e5"
            clip: true

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.dark ? "#3e3e3e" : "#f3f3f3"
            }

            Item {
                anchors.left: parent.left
                y: 0
                width: Math.max(4, Math.round(368 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                clip: true
                Rectangle {
                    width: Math.max(8, parent.width)
                    height: 8
                    radius: 4
                    color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
                }
            }
        }

        // Disclosure triangle (20, 92, 13×13) + "Show Details" (43, 91, 11pt)
        Item {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 91
            width: 112
            height: 15

            Canvas {
                id: disclosureChev
                anchors.left: parent.left
                y: 1
                width: 13
                height: 13
                transform: Scale { origin.x: disclosureChev.width / 2; xScale: (!sheet.showDetails && Theme.isRtl) ? -1 : 1 }
                property bool dark: sheet.dark
                property bool openState: sheet.showDetails
                onDarkChanged: requestPaint()
                onOpenStateChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = sheet.chevronInk;
                    c.lineWidth = 1.75;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    if (sheet.showDetails) {
                        c.moveTo(2.5, 4.5);
                        c.lineTo(6.5, 8.5);
                        c.lineTo(10.5, 4.5);
                    } else {
                        c.moveTo(5.0, 2.5);
                        c.lineTo(9.0, 6.25);
                        c.lineTo(5.0, 10.0);
                    }
                    c.stroke();
                }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 23
                y: 0
                height: 14
                text: sheet.showDetails ? qsTr("Hide Details") : qsTr("Show Details")
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.showDetails = !sheet.showDetails
            }
        }

        // Expandable details table box (20, 110, 440×120)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 110
            width: 440
            height: 120
            visible: sheet.showDetails
            color: sheet.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: sheet.dark ? "#353535" : "#d8d8d8"
            clip: true

            Flickable {
                anchors.fill: parent
                anchors.margins: 6
                contentWidth: width
                contentHeight: logText.implicitHeight
                clip: true

                Text {
                    id: logText
                    width: parent.width
                    text: sheet.detailsText
                    textFormat: Text.PlainText
                    color: sheet.labelInk
                    font.family: Theme.monoFont
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                }
            }
        }

        // Cancel button (394, card.height - 44, 66×24, r=7)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 394
            y: card.height - 44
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
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}

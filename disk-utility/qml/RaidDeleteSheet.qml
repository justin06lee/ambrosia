import QtQuick
import QtQuick.Effects
import Ambrosia

// Delete RAID set progress sheet, pixel-matched to macOS 26 Disk Utility's
// SURAIDDeleteSheet.nib (480×174 pt collapsed, expandable Show Details log).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string raidName: "Disk"
    property real progress: 0.0
    property bool showDetails: false
    property string detailsText: ""
    property var onCancel: null

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#363636" : "#e3e3e3")
        : (Theme.dark ? "#303030" : "#dadada")
    readonly property color ctrlPressed: Theme.dark ? "#464544" : "#cacaca"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#212121"
    readonly property color chevronInk: Theme.dark ? "#808080" : "#bfbfbf"

    function open(name, cb) {
        raidName = name || "Disk";
        progress = 0.0;
        showDetails = false;
        detailsText = "Preparing to delete RAID set \"" + raidName + "\"…";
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
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: sheet.showDetails ? 294 : 174
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (20, 17) — empty in nib until bound at runtime
        DiskIcon {
            x: 20
            y: 17
            width: 64
            height: 64
            kind: "internal"
            visible: !sheet.matchNib
        }

        // Bold title: NSTextField x=90 (+2pt inset = 92), y_top=17, h=16
        Text {
            x: 92
            y: 17
            width: 368
            height: 16
            text: "Deleting RAID set \"" + sheet.raidName + "\""
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Progress bar (92, 67, 368×8, r=4, 0.5pt rim)
        Rectangle {
            x: 92
            y: 67
            width: 368
            height: 8
            radius: 4
            color: Theme.dark ? "#303030" : "#dedede"
            border.width: 0.5
            border.color: Theme.dark ? "#383838" : "#cecece"

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, Math.round(368 * Math.max(0, Math.min(1, sheet.progress))))
                height: 8
                radius: 4
                color: sheet.activeControls ? sheet.accentBlue : "#aaaaaa"
            }
        }

        // Disclosure triangle (20, 89, 13×13) + "Show Details" (43, 88, 11pt)
        Item {
            x: 20
            y: 88
            width: 112
            height: 15

            Canvas {
                id: disclosureChev
                x: 0
                y: 1
                width: 13
                height: 13
                property bool dark: Theme.dark
                property bool openState: sheet.showDetails
                onDarkChanged: requestPaint()
                onOpenStateChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = sheet.chevronInk;
                    c.lineWidth = 1.45;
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
                x: 23
                y: 0
                height: 14
                text: sheet.showDetails ? "Hide Details" : "Show Details"
                color: sheet.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.showDetails = !sheet.showDetails
            }
        }

        // Expandable details table box (20, 110, 440×120)
        Rectangle {
            x: 20
            y: 110
            width: 440
            height: 120
            visible: sheet.showDetails
            color: Theme.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: Theme.dark ? "#353535" : "#d8d8d8"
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
                    color: sheet.labelInk
                    font.family: Theme.monoFont
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                }
            }
        }

        // Cancel button (394, card.height - 44, 66×24, r=6)
        Rectangle {
            x: 394
            y: card.height - 44
            width: 66
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}

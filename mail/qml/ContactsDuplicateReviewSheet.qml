import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts duplicate card conflict review sheet, pixel-matched to macOS 27.3
// Contacts.app's ABDuplicateReviewSheet.nib (721×455 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 721
    implicitHeight: 455

    property int selectedAction: 0 // 0=Keep Old, 1=Keep New, 2=Keep Both, 3=Update
    property bool applyToAll: false
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls ? accentBlue : (dark ? "#424141" : "#dbdbdb")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color ink: dark ? "#e0e0e0" : "#242424"

    function open(cb) {
        selectedAction = 0;
        applyToAll = false;
        onChoice = cb || null;
        visible = true;
    }

    function choose(res) {
        const cb = onChoice;
        visible = false;
        onChoice = null;
        if (cb) cb(res, selectedAction, applyToAll);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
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
        width: 721
        height: 455
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top 4-column conflict resolution bar (20, 8, 681×35)
        Repeater {
            model: [
                { label: "Keep Old",  x: 20.0,  w: 164.5, leftCol: "#e69a28", rightCol: "#5a5858", arrow: false },
                { label: "Keep New",  x: 192.5, w: 164.0, leftCol: "#5a5858", rightCol: "#9bc64c", arrow: false },
                { label: "Keep Both", x: 364.5, w: 164.5, leftCol: "#e69a28", rightCol: "#9bc64c", arrow: false },
                { label: "Update",    x: 537.0, w: 164.0, leftCol: "#e69a28", rightCol: "#9bc64c", arrow: true  }
            ]
            Item {
                x: modelData.x; y: 8; width: modelData.w; height: 35

                // Original Ambrosia dual mini-card glyph (centered, 48×19)
                Canvas {
                    x: Math.round((parent.width - 48) / 2)
                    y: 0
                    width: 48
                    height: 19
                    property string lc: modelData.leftCol
                    property string rc: modelData.rightCol
                    property bool hasArrow: modelData.arrow
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        // Left card
                        c.fillStyle = lc;
                        c.fillRect(6, 3, 15, 13);
                        c.fillStyle = "rgba(0,0,0,0.22)";
                        c.fillRect(8, 5, 4, 4);
                        c.fillRect(14, 6, 5, 1.5);
                        c.fillRect(14, 9, 5, 1.5);
                        // Right card
                        c.fillStyle = rc;
                        c.fillRect(27, 3, 15, 13);
                        c.fillStyle = "rgba(0,0,0,0.22)";
                        c.fillRect(29, 5, 4, 4);
                        c.fillRect(35, 6, 5, 1.5);
                        c.fillRect(35, 9, 5, 1.5);
                        // Optional merge arrow
                        if (hasArrow) {
                            c.fillStyle = "#1a1a1a";
                            c.strokeStyle = "#ffffff";
                            c.lineWidth = 1;
                            c.beginPath();
                            c.moveTo(28, 8); c.lineTo(28, 11); c.lineTo(23, 11);
                            c.lineTo(23, 13.5); c.lineTo(18.5, 9.5); c.lineTo(23, 5.5);
                            c.lineTo(23, 8); c.closePath();
                            c.fill(); c.stroke();
                        }
                    }
                }

                Text {
                    x: 0; y: 21; width: parent.width; height: 14
                    text: modelData.label
                    color: sheet.ink
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sheet.selectedAction = index
                }
            }
        }

        // Small circular "?" help button (20, 419, 20×20)
        Rectangle {
            x: 20; y: 419; width: 20; height: 20; radius: 10
            color: helpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "?"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
        }

        // "Apply to All" checkbox (51, 421, 16×16)
        Item {
            x: 51; y: 421; width: 110; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: sheet.applyToAll ? sheet.checkOnFill : sheet.checkOffFill
                Canvas {
                    anchors.fill: parent
                    visible: sheet.applyToAll
                    property color ink: sheet.checkGlyph
                    onInkChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        if (!c) return;
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = ink; c.lineWidth = 1.7;
                        c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(4.0, 8.3); c.lineTo(6.8, 11.2); c.lineTo(12.0, 4.8);
                        c.stroke();
                    }
                }
            }
            Text {
                x: 22; y: 0; height: 16
                text: "Apply to All"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.applyToAll = !sheet.applyToAll }
        }

        // Cancel button (557, 417, 66×24, r=7)
        Rectangle {
            x: 557; y: 417; width: 66; height: 24; radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.choose("cancel") }
        }

        // Import button (637, 417, 64×24, r=7)
        Rectangle {
            x: 637; y: 417; width: 64; height: 24; radius: 7
            color: impMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "Import"
                color: sheet.activeControls ? "#ffffff" : sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: impMa; anchors.fill: parent; onClicked: sheet.choose("import") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}

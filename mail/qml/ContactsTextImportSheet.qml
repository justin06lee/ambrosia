import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts CSV/text-file column mapping import sheet, pixel-matched to
// macOS 27.3 Contacts.app's ABTextFileImport.nib (648×404 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 648
    implicitHeight: 404

    property bool ignoreFirstCard: false
    property string cardCounter: "X of Y"
    property string fileColumnTitle: "File.txt"
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color zebraFill: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color colDivider: dark ? "#424242" : "#e5e5e5"
    readonly property color headerInk: dark ? "#ffffff" : "#343434"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: activeControls ? accentBlue : (dark ? "#424141" : "#dbdbdb")
    readonly property color checkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color placeholderInk: dark ? "#a5a5a5" : "#808080"

    function open(filename, cb) {
        fileColumnTitle = filename || "File.txt";
        ignoreFirstCard = false;
        onChoice = cb || null;
        visible = true;
    }

    function choose(res) {
        const cb = onChoice;
        visible = false;
        onChoice = null;
        if (cb) cb(res, ignoreFirstCard);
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
        width: 648
        height: 404
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Left field-mapping zebra table (12, 12, 291×347)
        Rectangle {
            x: 12; y: 12; width: 291; height: 347
            color: sheet.tableFill
            border.width: 1
            border.color: sheet.tableBorder

            Item {
                x: 1; y: 1; width: 289; height: 27
                Text {
                    x: 10; y: 6; width: 120; height: 15
                    text: "Contacts"
                    color: sheet.headerInk
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }
                Rectangle { x: 133; y: 6; width: 1; height: 16; color: sheet.colDivider }
                Text {
                    x: 140; y: 6; width: 140; height: 15
                    text: sheet.fileColumnTitle
                    color: sheet.headerInk
                    font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }

            Rectangle { x: 1; y: 28; width: 289; height: 1; color: sheet.headerLine }
            Rectangle { x: 1; y: 29; width: 289; height: 0.5; color: sheet.headerShadow }

            // Alternating 18pt zebra stripes (starting at y=18 inside body)
            Item {
                x: 1; y: 29.5; width: 289; height: 316.5
                clip: true
                Repeater {
                    model: 9
                    Rectangle {
                        x: 0; y: 17.5 + index * 36; width: 289; height: 18
                        color: sheet.zebraFill
                    }
                }
            }
        }

        // "Ignore first card" checkbox (12, 372, 16×16)
        Item {
            x: 12; y: 372; width: 130; height: 16
            Rectangle {
                width: 16; height: 16; radius: 4.5
                color: sheet.ignoreFirstCard ? sheet.checkOnFill : sheet.checkOffFill
                Canvas {
                    anchors.fill: parent
                    visible: sheet.ignoreFirstCard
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
                text: "Ignore first card"
                color: sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sheet.ignoreFirstCard = !sheet.ignoreFirstCard }
        }

        // Right preview banner ("First Card / Contains Column Headers", 376.5, 167.5, 187.5×34)
        Rectangle {
            x: 376.5; y: 167.5; width: 187.5; height: 34
            color: sheet.matchNib ? "#ffffff" : "transparent"
            Text {
                anchors.fill: parent
                text: "First Card\nContains Column Headers"
                color: sheet.placeholderInk
                font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                lineHeight: 1.04
                renderType: Text.NativeRendering
            }
        }

        // Counter "X of Y" (338, 372, 40×14)
        Text {
            x: 338; y: 372; width: 40; height: 14
            text: sheet.cardCounter
            color: sheet.ink
            font.family: Theme.uiFont; font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Cancel button (381, 366, 117.5×24, r=7)
        Rectangle {
            x: 381; y: 366; width: 117.5; height: 24; radius: 7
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

        // OK button (510.5, 366, 117.5×24, r=7)
        Rectangle {
            x: 510.5; y: 366; width: 117.5; height: 24; radius: 7
            color: okMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "OK"
                color: sheet.activeControls ? "#ffffff" : sheet.ink
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.choose("ok") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}

import QtQuick
import QtQuick.Effects
import Ambrosia

// Contacts import review confirmation sheet, pixel-matched to macOS 27.3
// Contacts.app's ABImportReviewPanel.nib (456×137 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 456
    implicitHeight: 137

    property string headingText: "Importing one card"
    property string messageText: "One new card will be added."
    property string reviewLabel: "<Don't localize this>"
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(heading, msg, reviewText, cb) {
        headingText = heading || "Importing one card";
        messageText = msg || "One new card will be added.";
        reviewLabel = reviewText || "Review Duplicates…";
        onChoice = cb || null;
        visible = true;
    }

    function choose(res) {
        const cb = onChoice;
        visible = false;
        onChoice = null;
        if (cb) cb(res);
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
        width: 456
        height: 137
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 sky-blue folder emblem (15, 16)
        Canvas {
            x: 15; y: 16; width: 64; height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath(); c.roundedRect(3, 8, 22, 11, 3, 3); c.fill();
                c.beginPath(); c.roundedRect(3, 12, 58, 42, 4, 4); c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8"); g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath(); c.roundedRect(3, 17, 58, 39, 4, 4); c.fill();
            }
        }

        // Bold 13pt heading (97, 15, 339×16)
        Text {
            x: 97; y: 15; width: 339; height: 16
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // 11pt body (97, 39, 339×14)
        Text {
            x: 97; y: 39; width: 339; height: 14
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // Circular "?" help button (15, 95, 24×24)
        Rectangle {
            x: 15; y: 95; width: 24; height: 24; radius: 12
            color: helpMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "?"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
                renderType: Text.NativeRendering
            }
            MouseArea { id: helpMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
        }

        // Review Duplicates button (63, 95, 148×24, r=7)
        Rectangle {
            x: 63; y: 95; width: 148; height: 24; radius: 7
            color: revMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: sheet.reviewLabel
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: revMa; anchors.fill: parent; onClicked: sheet.choose("review") }
        }

        // Cancel button (271, 95, 78×24, r=7)
        Rectangle {
            x: 271; y: 95; width: 78; height: 24; radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.choose("cancel") }
        }

        // Import button (363, 95, 78×24, r=7)
        Rectangle {
            x: 363; y: 95; width: 78; height: 24; radius: 7
            color: impMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: "Import"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: impMa; anchors.fill: parent; onClicked: sheet.choose("import") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}

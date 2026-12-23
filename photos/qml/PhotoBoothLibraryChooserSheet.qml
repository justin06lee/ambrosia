import QtQuick
import QtQuick.Effects
import Ambrosia

// Photo Booth missing library chooser sheet, pixel-matched to macOS 27.3
// Photo Booth.app's LibraryChooser.nib (464×151 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 464
    implicitHeight: 151

    property bool cannotCreateMode: false
    property string headingText: cannotCreateMode
        ? "Photo Booth cannot create the photo library."
        : "Photo Booth could not locate your photo library."
    property string messageText: ""
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(cannotCreate, cb) {
        cannotCreateMode = Boolean(cannotCreate);
        onChoice = cb || null;
        visible = true;
    }

    function choose(res) {
        const cb = onChoice; visible = false; onChoice = null;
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
        width: 464
        height: 151
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 sky-blue folder emblem (15, 28)
        Canvas {
            x: 15; y: 28; width: 64; height: 64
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

        // Bold 13pt heading (92, 20, 354×17)
        Text {
            x: 92; y: 20; width: 354; height: 17
            text: sheet.headingText
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        // 11pt body (92, 45, 354×51)
        Text {
            x: 92; y: 45; width: 354; height: 51
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 11
            wrapMode: Text.WordWrap
            renderType: Text.NativeRendering
        }

        // Quit button (20, 108, 50×24 in locate mode; 243, 108, 50×24 in cannotCreate mode)
        Rectangle {
            x: sheet.cannotCreateMode ? 243 : 20; y: 108; width: 50; height: 24; radius: 7
            color: quitMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Quit"
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: quitMa; anchors.fill: parent; onClicked: sheet.choose("quit") }
        }

        // Create New... button (192, 108, 105.5×24, locate mode only)
        Rectangle {
            visible: !sheet.cannotCreateMode
            x: 192; y: 108; width: 105.5; height: 24; radius: 7
            color: newMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Create New..."
                color: sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: newMa; anchors.fill: parent; onClicked: sheet.choose("create") }
        }

        // Choose Existing... / Choose Location... button
        Rectangle {
            x: sheet.cannotCreateMode ? 307 : 311.5; y: 108
            width: sheet.cannotCreateMode ? 137 : 132.5; height: 24; radius: 7
            color: chsMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: sheet.cannotCreateMode ? "Choose Location..." : "Choose Existing..."
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont; font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: chsMa; anchors.fill: parent; onClicked: sheet.choose("choose") }
        }
    }

    Keys.onEscapePressed: choose("quit")
}

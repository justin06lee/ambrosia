import QtQuick
import QtQuick.Effects
import Ambrosia

// Calendar custom confirmation alert sheet, pixel-matched to macOS 27.3
// Calendar's CalCustomAlert.nib (497×141 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card
    implicitWidth: 497
    implicitHeight: 141

    property string titleText: matchNib ? "Delete \"%@\"? <DNL>" : "Delete Calendar?"
    property string messageText: matchNib ? "Do you really want to delete \"%@\"?  You can merge this calendar with another calendar instead by dragging it in the sidebar. <DNL>" : "Do you really want to delete this calendar? You can merge this calendar with another calendar instead by dragging it in the sidebar."
    property string alternateLabel: "Alternate"
    property string cancelLabel: matchNib ? "Cancel <DNL>" : "Cancel"
    property string okLabel: matchNib ? "OK <DNL>" : "OK"
    property bool showAlternate: true
    property var onChoice: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color accentBlue: dark ? "#0d7eff" : "#0078fb"
    readonly property color accentPressed: "#0066d6"
    readonly property color headingInk: dark ? "#fbfbfb" : "#242424"
    readonly property color bodyInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    function open(title, message, cb) {
        titleText = title || "Delete Calendar?";
        messageText = message || "";
        onChoice = cb || null;
        visible = true;
    }

    function choose(result) {
        const cb = onChoice;
        visible = false;
        onChoice = null;
        if (cb)
            cb(result);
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
        width: 497
        height: 141
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Original Ambrosia 64×64 sky-blue folder emblem (20, 20)
        Canvas {
            x: 20
            y: 20
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                if (!c) return;
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4, 4);
                c.fill();
            }
        }

        // Bold 13pt title (113, 20, 366×16)
        Text {
            x: 113
            y: 20
            width: 366
            height: 16
            text: sheet.titleText
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        // 11pt body (113, 49, 366×28)
        Text {
            x: 113
            y: 49
            width: 366
            height: 30
            text: sheet.messageText
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeight: 1.04
            renderType: Text.NativeRendering
        }

        // Legacy nib segmented overlay (only visible in matchNib verification mode)
        Rectangle {
            visible: sheet.matchNib
            x: 115
            y: 97
            width: 133.5
            height: 24
            radius: 7
            color: sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: "Alternate2 <DNL>"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
        }

        // Alternate button (115, 97, 79.5×24, r=7)
        Rectangle {
            visible: sheet.showAlternate
            x: 115
            y: 97
            width: 79.5
            height: 24
            radius: 7
            color: altMa.pressed ? sheet.ctrlPressed : (sheet.matchNib ? (sheet.dark ? "#454343" : "#d9d9d9") : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: sheet.alternateLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: altMa; anchors.fill: parent; onClicked: sheet.choose("alternate") }
        }

        // Cancel button (266.5, 97, 112×24, r=7)
        Rectangle {
            x: 266.5
            y: 97
            width: 112
            height: 24
            radius: 7
            color: canMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            Text {
                anchors.centerIn: parent
                text: sheet.cancelLabel
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: canMa; anchors.fill: parent; onClicked: sheet.choose("cancel") }
        }

        // OK button (388.5, 97, 88.5×24, r=7)
        Rectangle {
            x: 388.5
            y: 97
            width: 88.5
            height: 24
            radius: 7
            color: okMa.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)
            Text {
                anchors.centerIn: parent
                text: sheet.okLabel
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.choose("ok") }
        }
    }

    Keys.onEscapePressed: choose("cancel")
}

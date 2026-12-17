import QtQuick
import QtQuick.Effects
import Ambrosia
import Music

// File ▸ Edit Playlist Description…, pixel-matched to macOS 26 Music's
// PlaylistDescriptionDialog.nib (553×390 pt sheet: 34 pt bold playlist title,
// 513×270 borderless description editor, Cancel and OK buttons).
Item {
    id: sheet

    property bool activeControls: true
    property alias cardItem: card
    property string heading: "Playlist Description"
    property string descriptionText: ""
    signal saved(string description)

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color placeholderInk: Theme.dark ? "#6e6e6e" : "#8e8e8e"

    function open(titleText, currentDesc) {
        heading = titleText || "Playlist Description";
        descriptionText = currentDesc || "";
        descEdit.text = descriptionText;
        visible = true;
        descEdit.forceActiveFocus();
    }

    function dismiss() {
        visible = false;
    }

    function submit() {
        descriptionText = descEdit.text;
        visible = false;
        saved(descriptionText);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 553
        height: 390
        radius: 16
        color: sheet.ground
        border.width: 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Large 34 pt Bold title (x=20, y=13.5)
        Text {
            x: 20; y: 13.5; width: 513
            elide: Text.ElideRight
            text: sheet.heading
            font.family: Theme.uiFont
            font.pixelSize: 34
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Borderless scrollable description editor (x=20, y=60, w=513, h=270)
        Flickable {
            x: 20; y: 60; width: 513; height: 270
            contentHeight: Math.max(height, descEdit.implicitHeight + 12)
            clip: true

            Text {
                visible: descEdit.text.length === 0 && sheet.activeControls
                x: 2; y: 2
                text: "Add a description for this playlist…"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.placeholderInk
                renderType: Text.NativeRendering
            }

            TextEdit {
                id: descEdit
                width: parent.width
                height: Math.max(parent.height, implicitHeight)
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.bodyInk
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Cancel button (x=351, y=346, w=74, h=24, r=6.5)
        Rectangle {
            x: 351; y: 346; width: 74; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=459, y=346, w=74, h=24, r=6.5)
        Rectangle {
            x: 459; y: 346; width: 74; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
}

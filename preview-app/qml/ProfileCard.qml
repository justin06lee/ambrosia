import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Tools ▸ Assign Profile…, pixel-matched to macOS 26 Preview's
// PVProfileSelector.nib (426×137 pt sheet: bold "Assign ColorSync Profile to Image"
// heading, "ColorSync Profile:" pop-up button, Cancel and OK buttons).
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property alias cardItem: card
    property string profile: "Existing Profile in Image"
    property var profiles: [
        "Existing Profile in Image",
        "sRGB IEC61966-2.1",
        "Display P3",
        "Adobe RGB (1998)",
        "Generic RGB Profile",
        "Generic CMYK Profile",
        "Generic Gray Gamma 2.2 Profile",
        "ITU-R BT.2020"
    ]
    property bool menuOpen: false
    signal assigned(string profileName)

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"

    function open(currentProfile) {
        profile = currentProfile || "Existing Profile in Image";
        menuOpen = false;
        visible = true;
    }

    function dismiss() {
        menuOpen = false;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function submit() {
        const chosen = profile;
        menuOpen = false;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        assigned(chosen);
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
        width: 426
        height: 137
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
            onPressed: sheet.menuOpen = false
        }

        // Bold heading (x=20, y=19.5, 13 pt Bold)
        Text {
            x: 20; y: 19.5; width: 386
            text: "Assign ColorSync Profile to Image"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "ColorSync Profile:" label (x=20, y=59.5, 13 pt Regular)
        Text {
            x: 20; y: 59.5
            text: "ColorSync Profile:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Profile pop-up button (x=149, y=55, w=257, h=24, r=6.5)
        Rectangle {
            x: 149; y: 55; width: 257; height: 24; radius: 6.5
            color: popMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                x: 11.5
                width: parent.width - 32
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: sheet.profile
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                width: 10; height: 14
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.4;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.0, 5.2);
                    ctx.lineTo(5.0, 2.2);
                    ctx.lineTo(8.0, 5.2);
                    ctx.moveTo(2.0, 8.8);
                    ctx.lineTo(5.0, 11.8);
                    ctx.lineTo(8.0, 8.8);
                    ctx.stroke();
                }
            }

            MouseArea {
                id: popMa
                anchors.fill: parent
                onClicked: sheet.menuOpen = !sheet.menuOpen
            }
        }

        // Profile dropdown menu
        Rectangle {
            visible: sheet.menuOpen
            z: 30
            x: 149; y: 81; width: 257
            height: popCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: sheet.profiles
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            x: 18; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData === sheet.profile
                            x: 5; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: itemMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.profile = modelData;
                                sheet.menuOpen = false;
                            }
                        }
                    }
                }
            }
        }

        // Cancel button (x=262, y=93, w=66, h=24, r=6.5)
        Rectangle {
            x: 262; y: 93; width: 66; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                text: "Cancel"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=340, y=93, w=66, h=24, r=6.5)
        Rectangle {
            x: 340; y: 93; width: 66; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "OK"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }
}

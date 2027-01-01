import QtQuick
import QtQuick.Effects
import Ambrosia
import Preview

// Tools ▸ Assign Profile…, pixel-matched to live active macOS 27.3 Preview
// (554×137 pt sheet, radius 26: bold "Assign ColorSync Profile to Image"
// heading, "ColorSync Profile:" pop-up button, Cancel and OK buttons).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool dark: Theme.dark
    property bool activeControls: true
    property alias cardItem: card
    property string profile: "Existing Profile in Image"
    property var profiles: [
        "Existing Profile in Image",
        "ACES CG Linear (Academy Color Encoding System AP1)",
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

    function profileLabel(name) {
        return name === "Existing Profile in Image"
            ? (App ? App.displayProfileName(name) : qsTr("Existing Profile in Image"))
            : name;
    }

    readonly property color ground: dark ? "#322e2a" : "#ffffff"
    readonly property color btnFace: dark ? "#45413d" : "#efefef"
    readonly property color btnPressed: dark ? "#534f4b" : "#dcdcdc"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: dark ? "#e5e5e4" : "#242424"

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

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: {
            if (sheet.menuOpen) sheet.menuOpen = false;
            else sheet.dismiss();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.visible && !sheet.menuOpen
        onActivated: sheet.submit()
    }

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
        width: 554
        height: 137
        radius: 17
        color: sheet.ground
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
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

        // Bold heading (x=20, y=20.5, 13 pt Bold)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 20.5; width: 386
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Assign ColorSync Profile to Image")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 700
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // "ColorSync Profile:" label (x=21, y=59.5, 13 pt Regular)
        Text {
            id: profileLabel
            anchors.left: parent.left
            anchors.leftMargin: 21
            y: 59.5
            horizontalAlignment: Text.AlignLeft
            text: qsTr("ColorSync Profile:")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(13, text)
            font.variableAxes: ({ "opsz": 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Profile pop-up button (x=149.5, y=55, w=384.5, h=24, r=6; widens gap cleanly for longer Arabic label)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(149.5, 21 + profileLabel.implicitWidth + 10)
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 55; height: 24; radius: 6
            color: popMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 11.5
                anchors.right: parent.right
                anchors.rightMargin: 20.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: sheet.profileLabel(sheet.profile)
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }

            Canvas {
                width: 10; height: 12
                anchors.right: parent.right
                anchors.rightMargin: 9.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                property color inkColor: sheet.bodyInk
                onInkColorChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = inkColor;
                    ctx.lineWidth = 1.45;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(2.0, 4.5);
                    ctx.lineTo(5.0, 1.5);
                    ctx.lineTo(8.0, 4.5);
                    ctx.moveTo(2.0, 7.5);
                    ctx.lineTo(5.0, 10.5);
                    ctx.lineTo(8.0, 7.5);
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
            anchors.left: parent.left
            anchors.leftMargin: 149
            y: 81; width: 385
            height: popCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: popCol
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: parent.right
                anchors.rightMargin: 4
                y: 4
                Repeater {
                    model: sheet.profiles
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: itemMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 18
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignLeft
                            elide: Text.ElideRight
                            text: sheet.profileLabel(modelData)
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: itemMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData === sheet.profile
                            anchors.left: parent.left
                            anchors.leftMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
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

        // Cancel button (x=390, y=93, w=66, h=24, r=6.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 390
            y: 93; width: 66; height: 24; radius: 6.5
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=468, y=93, w=66, h=24, r=6.5)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 468
            y: 93; width: 66; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? Theme.accent.pressed : (Theme.accentName === "blue" ? "#007aff" : Theme.accent.bg)
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: ({ "opsz": 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible
        paused: sheet.menuOpen
        target: card
    }
}

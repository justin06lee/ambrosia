import QtQuick
import QtQuick.Effects
import Ambrosia
import DiskUtility

// Images ▸ Resize…, pixel-matched to macOS 26 Disk Utility's
// ResizeImageController.nib (388×103 pt sheet: "New Size:" label,
// 214×26 numeric text field, 60×24 unit pop-up, Cancel / Resize buttons).
Item {
    id: sheet

    required property var window
    property bool activeControls: true
    property alias cardItem: card
    property string unit: "GB"
    property var units: ["KB", "MB", "GB", "TB"]
    property bool unitMenuOpen: false
    property var onAccepted: null

    readonly property bool canSubmit: {
        const v = parseFloat(sizeInput.text.trim());
        return !isNaN(v) && v > 0;
    }
    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldRim: Theme.dark ? "#333333" : "#d9d9d9"
    readonly property color btnFace: activeControls
        ? (Theme.dark ? "#363636" : "#efefef")
        : (Theme.dark ? "#303030" : "#ebebeb")
    readonly property color btnPressed: Theme.dark ? "#464544" : "#dcdcdc"
    readonly property color btnDisabled: Theme.dark ? "#2b2b2b" : "#f7f7f7"
    readonly property color ink: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#262626"
    readonly property color disabledInk: Theme.dark ? "#666666" : "#b8b8b8"

    function open(initialSize, initialUnit, cb) {
        sizeInput.text = initialSize || "";
        unit = initialUnit || "GB";
        unitMenuOpen = false;
        onAccepted = cb || null;
        visible = true;
        sizeInput.forceActiveFocus();
        sizeInput.selectAll();
    }

    function dismiss() {
        unitMenuOpen = false;
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function submit() {
        if (!canSubmit) return;
        const cb = onAccepted;
        const sz = parseFloat(sizeInput.text.trim());
        const u = unit;
        unitMenuOpen = false;
        onAccepted = null;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        if (cb) cb(sz, u);
    }

    anchors.fill: parent
    visible: false
    z: 35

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
        width: 388
        height: 103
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
            onPressed: sheet.unitMenuOpen = false
        }

        // "New Size:" label (x=20, y=19, 13 pt Regular)
        Text {
            x: 20; y: 19
            text: "New Size:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: 400
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Numeric text field (x=87, y=14, w=214, h=26, r=7.5)
        Rectangle {
            x: 87; y: 14; width: 214; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: sizeInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: sizeInput
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: Text.AlignVCenter
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: sheet.ink
                selectionColor: "#017aff"
                selectedTextColor: "#ffffff"
                clip: true
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }
        }

        // Unit pop-up button (x=308, y=15, w=60, h=24, r=6.5)
        Rectangle {
            id: unitBtn
            x: 308; y: 15; width: 60; height: 24; radius: 6.5
            color: unitMa.pressed ? sheet.btnPressed : sheet.btnFace

            Text {
                x: 11
                anchors.verticalCenter: parent.verticalCenter
                text: sheet.unit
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
                id: unitMa
                anchors.fill: parent
                onClicked: sheet.unitMenuOpen = !sheet.unitMenuOpen
            }
        }

        // Unit dropdown menu
        Rectangle {
            visible: sheet.unitMenuOpen
            z: 30
            x: 308; y: 41; width: 60
            height: unitCol.implicitHeight + 8
            radius: 7
            color: Theme.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1
            border.color: Theme.dark ? "#464646" : "#d8d8d8"

            Column {
                id: unitCol
                x: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: sheet.units
                    delegate: Rectangle {
                        required property string modelData
                        width: parent.width; height: 22; radius: 4
                        color: uMa.containsMouse ? "#017aff" : "transparent"
                        Text {
                            x: 16; anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.family: Theme.uiFont; font.pixelSize: 12
                            color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        Text {
                            visible: modelData === sheet.unit
                            x: 4; anchors.verticalCenter: parent.verticalCenter
                            text: "✓"
                            font.family: Theme.uiFont; font.pixelSize: 11
                            color: uMa.containsMouse ? "#ffffff" : sheet.bodyInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: uMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                sheet.unit = modelData;
                                sheet.unitMenuOpen = false;
                            }
                        }
                    }
                }
            }
        }

        // Cancel button (x=224, y=59, w=66.5, h=24, r=6.5)
        Rectangle {
            x: 224; y: 59; width: 66.5; height: 24; radius: 6.5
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
            MouseArea {
                id: cancelMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Resize button (x=302, y=59, w=66.5, h=24, r=6.5)
        Rectangle {
            x: 302; y: 59; width: 66.5; height: 24; radius: 6.5
            color: !sheet.activeControls ? sheet.btnFace
                : !sheet.canSubmit ? sheet.btnDisabled
                : okMa.pressed ? "#0066d6" : "#017aff"
            Text {
                anchors.centerIn: parent
                text: "Resize"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && sheet.canSubmit) ? 500 : 400
                color: !sheet.activeControls ? sheet.bodyInk
                    : sheet.canSubmit ? "#ffffff" : sheet.disabledInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: okMa
                anchors.fill: parent
                enabled: sheet.canSubmit
                onClicked: sheet.submit()
            }
        }
    }
}

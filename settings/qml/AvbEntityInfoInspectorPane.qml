import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACManagementEntityInfoViewController.nib (793x425).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expanded: true
    property bool showWarning: true
    property string titleText: "Unconfigured Entity"
    property string entityId: "eid"
    property string entityName: "ename"
    property string vendorName: "placeholder"
    property string modelName: "modname"
    property string firmwareVersion: "fver"
    property string serialNumber: "snum"
    property string groupName: "gname"
    property string associationId: "aid"
    property var configurationItems: ["Item 1"]
    property int configurationIndex: 0
    property string milanWarning: "Warning: This entity implements Avnu Milan and may not be compliant with IEEE 1722.1. Some features may not function correctly."
    property string registrationWarning: "Warning: The controller failed to register for automatic updates from the entity. The state displayed may not be the current state of the entity."

    signal identifyClicked()
    signal entityNameEdited(string value)
    signal groupNameEdited(string value)
    signal associationIdEdited(string value)
    signal configurationChanged(int index)

    implicitWidth: 793
    implicitHeight: 425

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#d2d2d2" : "#404040"
    readonly property color valueInk: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color fieldInk: dark ? "#e1e1e1" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPress: dark ? "#464444" : "#dcdcdc"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disclInk: dark ? "#808080" : "#bfbfbf"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Header disclosure button
    Canvas {
        id: disclCanvas
        x: 0; y: 0; width: 13; height: 13
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.disclInk;
            ctx.lineWidth = 1.5;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(5.0, 2.5);
            ctx.lineTo(8.8, 6.25);
            ctx.lineTo(5.0, 10.0);
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { disclCanvas.requestPaint(); } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = !root.expanded }
    }

    Text {
        x: 19; y: 0; width: 750; height: 14
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Original Ambrosia warning badge (top-right)
    Canvas {
        id: warnBadge
        visible: root.showWarning
        x: 774; y: 0; width: 15; height: 13
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = root.dark ? "#ffd601" : "#ffcc03";
            ctx.beginPath();
            ctx.moveTo(7.25, 0.8);
            ctx.quadraticCurveTo(8.1, 0.8, 8.6, 1.7);
            ctx.lineTo(13.6, 10.8);
            ctx.quadraticCurveTo(14.1, 12.1, 12.7, 12.2);
            ctx.lineTo(1.8, 12.2);
            ctx.quadraticCurveTo(0.4, 12.1, 0.9, 10.8);
            ctx.lineTo(5.9, 1.7);
            ctx.quadraticCurveTo(6.4, 0.8, 7.25, 0.8);
            ctx.closePath();
            ctx.fill();
            ctx.fillStyle = root.dark ? "#ffffff" : "#ffffff";
            ctx.beginPath();
            ctx.roundedRect(6.55, 3.8, 1.4, 4.4, 0.7, 0.7);
            ctx.fill();
            ctx.beginPath();
            ctx.arc(7.25, 10.1, 0.85, 0, Math.PI * 2);
            ctx.fill();
        }
        Connections { target: root; function onDarkChanged() { warnBadge.requestPaint(); } }
    }

    component SpinnerIcon: Canvas {
        id: sp
        width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var shades = root.dark
                ? ["#605f5f", "#585757", "#525050", "#494747", "#424040", "#3a3838", "#333131", "#2b2929"]
                : ["#b9b9b9", "#c2c2c2", "#cacaca", "#d3d3d3", "#dcdcdc", "#e5e5e5", "#eeeeee", "#f7f7f7"];
            ctx.lineWidth = 1.6;
            ctx.lineCap = "round";
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 - i * (Math.PI / 4);
                ctx.strokeStyle = shades[i];
                ctx.beginPath();
                ctx.moveTo(8 + Math.cos(ang) * 3.4, 8 + Math.sin(ang) * 3.4);
                ctx.lineTo(8 + Math.cos(ang) * 6.8, 8 + Math.sin(ang) * 6.8);
                ctx.stroke();
            }
        }
        Connections { target: root; function onDarkChanged() { sp.requestPaint(); } }
    }

    component ImageWellBezel: Canvas {
        id: bz
        width: 56; height: 58
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var rim = root.dark ? "#6a6969" : "#d3d3d3";
            var cap = root.dark ? "#2d2b2b" : "#f5f5f5";
            var topY = root.dark ? 1.8 : 3.2;
            // Top recessed cap (y=1..9.5 dark, y=3..9.5 light)
            ctx.save();
            ctx.beginPath();
            ctx.rect(0, 0, width, 9.5);
            ctx.clip();
            ctx.fillStyle = cap;
            ctx.beginPath();
            ctx.roundedRect(2.0, topY + 0.8, 52.0, 14.0, 4.5, 4.5);
            ctx.fill();
            ctx.strokeStyle = rim;
            ctx.lineWidth = root.dark ? 1.8 : 1.0;
            ctx.beginPath();
            ctx.roundedRect(1.8, topY, 52.4, 15.0, 5.0, 5.0);
            ctx.stroke();
            ctx.restore();
            // Bottom recessed cap (y=46.5..55.5)
            ctx.save();
            ctx.beginPath();
            ctx.rect(0, 46.5, width, 11.5);
            ctx.clip();
            ctx.fillStyle = cap;
            ctx.beginPath();
            ctx.roundedRect(2.0, 40.0, 52.0, 12.8, 4.5, 4.5);
            ctx.fill();
            ctx.strokeStyle = root.dark ? "#6a6969" : "#e3e3e3";
            ctx.lineWidth = root.dark ? 1.8 : 1.0;
            ctx.beginPath();
            ctx.roundedRect(1.8, 39.2, 52.4, 14.4, 5.0, 5.0);
            ctx.stroke();
            ctx.restore();
        }
        Connections { target: root; function onDarkChanged() { bz.requestPaint(); } }
    }

    // Static label/value rows
    Repeater {
        model: [
            { y: 19, lbl: "Entity ID:", val: root.entityId },
            { y: 67, lbl: "Vendor Name:", val: root.vendorName },
            { y: 87, lbl: "Model Name:", val: root.modelName },
            { y: 107, lbl: "Firmware Version:", val: root.firmwareVersion },
            { y: 127, lbl: "Serial Number:", val: root.serialNumber }
        ]
        delegate: Item {
            required property var modelData
            Text {
                x: 17; y: modelData.y; width: 243; height: 14
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.labelInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: modelData.y; width: 500; height: 14
                text: modelData.val
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Editable text field rows
    Repeater {
        model: [
            { y: 39, lbl: "Entity Name:", val: root.entityName, kind: "entity" },
            { y: 147, lbl: "Group Name:", val: root.groupName, kind: "group" },
            { y: 175, lbl: "Association ID:", val: root.associationId, kind: "assoc" }
        ]
        delegate: Item {
            required property var modelData
            Text {
                x: 17; y: modelData.y + 1; width: 243; height: 14
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.labelInk
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle {
                x: 266; y: modelData.y - 1; width: 502; height: 24; radius: 6
                color: root.fieldFill
                border.width: 1; border.color: root.fieldBorder
                TextInput {
                    x: 6; y: 5; width: parent.width - 12; height: 14
                    text: modelData.val
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: root.fieldInk
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    onEditingFinished: {
                        if (modelData.kind === "entity") { root.entityName = text; root.entityNameEdited(text); }
                        else if (modelData.kind === "group") { root.groupName = text; root.groupNameEdited(text); }
                        else { root.associationId = text; root.associationIdEdited(text); }
                    }
                }
            }
            SpinnerIcon { x: 773; y: modelData.y + 3 }
        }
    }

    // Current Configuration popup row
    Text {
        x: 17; y: 204; width: 243; height: 14
        text: "Current Configuration:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        id: cfgPop
        x: 267; y: 201; width: 500; height: 20; radius: 5.5
        color: cfgMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            x: 9; anchors.verticalCenter: parent.verticalCenter
            text: root.configurationItems.length > 0 ? root.configurationItems[root.configurationIndex % root.configurationItems.length] : ""
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlInk
        }
        Canvas {
            id: cfgChev
            x: parent.width - 17; y: 3; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.5, 5.4); ctx.lineTo(6.0, 2.9); ctx.lineTo(8.5, 5.4);
                ctx.moveTo(3.5, 8.6); ctx.lineTo(6.0, 11.1); ctx.lineTo(8.5, 8.6);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { cfgChev.requestPaint(); } }
        }
        MouseArea {
            id: cfgMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.configurationItems.length > 1) {
                    root.configurationIndex = (root.configurationIndex + 1) % root.configurationItems.length;
                    root.configurationChanged(root.configurationIndex);
                }
            }
        }
    }
    SpinnerIcon { x: 773; y: 203 }

    // Identify small push button
    Rectangle {
        x: 267; y: 225; width: 60; height: 20; radius: 5.5
        color: idMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Identify"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.ctrlInk
        }
        MouseArea { id: idMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.identifyClicked() }
    }

    // Vendor Image & Entity Image wells
    Text {
        x: 17; y: 252; width: 243; height: 14
        text: "Vendor Image:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    ImageWellBezel { x: 264; y: 248 }

    Text {
        x: 17; y: 308; width: 243; height: 14
        text: "Entity Image:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    ImageWellBezel { x: 264; y: 304 }

    // Warning paragraphs
    Text {
        x: 267; y: 363; width: 500
        text: root.milanWarning
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.valueInk
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
    }
    Text {
        x: 267; y: 397; width: 500
        text: root.registrationWarning
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.valueInk
        wrapMode: Text.WordWrap
        lineHeight: 14; lineHeightMode: Text.FixedHeight
    }
}

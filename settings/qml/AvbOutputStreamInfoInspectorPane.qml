import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACManagementOutputStreamInfoViewController.nib (793x794).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expanded: true
    property bool countersExpanded: true
    property bool connectionsExpanded: true
    property string titleText: "Unconfigured Output Stream"
    property string streamName: "placeholder"
    property var formatItems: ["Item 1"]
    property int formatIndex: 0
    property string maxTransitTime: "placeholder"
    property string noCountersText: "Stream has no counters"

    signal refreshCountersClicked()
    signal refreshConnectionsClicked()
    signal streamNameEdited(string value)
    signal maxTransitTimeEdited(string value)
    signal formatChanged(int index)

    implicitWidth: 793
    implicitHeight: 794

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
    readonly property color chkFill: dark ? "#343232" : "#ececec"
    readonly property color chkMark: dark ? "#666565" : "#afafaf"
    readonly property color chkInk: dark ? "#5a5959" : "#bdbdbd"
    readonly property color statusInk: dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component DisclosureArrow: Canvas {
        id: da
        width: 13; height: 13
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.disclInk;
            ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round";
            ctx.beginPath();
            ctx.moveTo(5.0, 2.5); ctx.lineTo(8.8, 6.25); ctx.lineTo(5.0, 10.0);
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { da.requestPaint(); } }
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
            ctx.lineWidth = 1.6; ctx.lineCap = "round";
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

    // Header
    DisclosureArrow {
        x: 0; y: 1.5
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = !root.expanded }
    }
    Text {
        x: 19; y: 1; width: 750; height: 14
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }
    Canvas {
        id: statusRing
        x: (root.matchNib && root.dark) ? 775 : 779; y: 1; width: 13; height: 13
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = root.statusInk;
            ctx.lineWidth = 1.3;
            ctx.beginPath();
            ctx.arc(6.5, 6.5, 5.4, 0, Math.PI * 2);
            ctx.stroke();
        }
        Connections { target: root; function onDarkChanged() { statusRing.requestPaint(); } }
    }

    // Stream Name field
    Text {
        x: 17; y: 27; width: 243; height: 14
        text: "Stream Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 266; y: 22; width: 502; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 14
            text: root.streamName
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onEditingFinished: { root.streamName = text; root.streamNameEdited(text); }
        }
    }
    SpinnerIcon { x: 775; y: 22 }

    // Stream Format popup
    Text {
        x: 17; y: 56; width: 243; height: 14
        text: "Stream Format:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 267; y: 53; width: 500; height: 20; radius: 5.5
        color: fmtMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            x: 9; anchors.verticalCenter: parent.verticalCenter
            text: root.formatItems.length > 0 ? root.formatItems[root.formatIndex % root.formatItems.length] : ""
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        Canvas {
            id: fmtChev
            x: parent.width - 17; y: 3; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.ctrlInk;
                ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.5, 5.4); ctx.lineTo(6.0, 2.9); ctx.lineTo(8.5, 5.4);
                ctx.moveTo(3.5, 8.6); ctx.lineTo(6.0, 11.1); ctx.lineTo(8.5, 8.6);
                ctx.stroke();
            }
            Connections { target: root; function onDarkChanged() { fmtChev.requestPaint(); } }
        }
        MouseArea {
            id: fmtMa
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.formatItems.length > 1) {
                    root.formatIndex = (root.formatIndex + 1) % root.formatItems.length;
                    root.formatChanged(root.formatIndex);
                }
            }
        }
    }
    SpinnerIcon { x: 775; y: 51 }

    // 3 stream identity rows
    Repeater {
        model: ["Stream ID:", "Stream VLAN ID:", "Stream Destination MAC:"]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 79 + index * 20; width: 243; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 79 + index * 20; width: 500; height: 14
                text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Maximum Transit Time field
    Text {
        x: 17; y: 144; width: 243; height: 14
        text: "Maximum Transit Time:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 266; y: 139; width: 502; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 14
            text: root.maxTransitTime
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onEditingFinished: { root.maxTransitTime = text; root.maxTransitTimeEdited(text); }
        }
    }
    SpinnerIcon { x: 775; y: 139 }

    // 4 MSRP rows
    Repeater {
        model: ["MSRP Accumulated Latency:", "MSRP Failure Bridge ID:", "MSRP Failure Reason:", "MSRP Failure Manufacturer:"]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 168 + index * 20; width: 243; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 168 + index * 20; width: 500; height: 14
                text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 6 disabled flag checkboxes
    Repeater {
        model: ["Connected", "Encrypted", "Streaming Wait", "Saved State", "Fast Connect Mode", "Class B"]
        delegate: Item {
            required property int index
            required property string modelData
            x: 267; y: 248 + index * 20; width: 500; height: 14
            Rectangle {
                width: 14; height: 14; radius: 4; color: root.chkFill
                Canvas {
                    id: cm
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = root.chkMark;
                        ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(3.6, 7.2); ctx.lineTo(6.0, 9.7); ctx.lineTo(10.5, 4.4);
                        ctx.stroke();
                    }
                    Connections { target: root; function onDarkChanged() { cm.requestPaint(); } }
                }
            }
            Text {
                x: 19; y: 0; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.chkInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Counters section
    DisclosureArrow {
        x: 248; y: 368
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.countersExpanded = !root.countersExpanded }
    }
    Text {
        x: 267; y: 368; width: 100; height: 14
        text: "Counters"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 267; y: 388; width: 500; height: 14
        text: root.noCountersText
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
        verticalAlignment: Text.AlignVCenter
    }

    // 16 counter rows
    Repeater {
        model: [
            "Stream Start:", "Stream Stop:", "Stream Interrupted:", "Media Reset:",
            "Timestamp Uncertain:", "Timestamp Valid:", "Timestamp Invalid:", "Frames Transmitted:",
            "Entity Specific 8:", "Entity Specific 7:", "Entity Specific 6:", "Entity Specific 5:",
            "Entity Specific 4:", "Entity Specific 3:", "Entity Specific 2:", "Entity Specific 1:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 408 + index * 20; width: 243; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 408 + index * 20; width: 500; height: 14
                text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Refresh Counters button
    Rectangle {
        x: 267; y: 728; width: 111.5; height: 20; radius: 5.5
        color: rcMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Refresh Counters"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        MouseArea { id: rcMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.refreshCountersClicked() }
    }

    // Connections section
    DisclosureArrow {
        x: 248; y: 754
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectionsExpanded = !root.connectionsExpanded }
    }
    Text {
        x: 267; y: 754; width: 120; height: 14
        text: "Connections"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 267; y: 774; width: 129.5; height: 20; radius: 5.5
        color: rnMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Refresh Connections"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        MouseArea { id: rnMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.refreshConnectionsClicked() }
    }
}

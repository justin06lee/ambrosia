import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACManagementPTPPortInfoViewController.nib (793x1818).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expanded: true
    property bool countersExpanded: true
    property string titleText: "Unconfigured PTP Port"
    property string portName: "placeholder"
    property string noCountersText: "PTP Port has no counters"

    signal refreshCountersClicked()
    signal refreshPortInfoClicked()
    signal setPortInfoClicked()
    signal setInitialIntervalsClicked()
    signal setRemoteIntervalsClicked()
    signal setOverridesClicked()
    signal portNameEdited(string value)

    implicitWidth: 793
    implicitHeight: 1818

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

    component DisabledFlagRow: Item {
        property string flagText: ""
        x: 267; width: 500; height: 14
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
            x: 19; y: 0; height: 14; text: parent.flagText
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.chkInk
            verticalAlignment: Text.AlignVCenter
        }
    }

    // Header
    DisclosureArrow {
        x: 0; y: 0
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = !root.expanded }
    }
    Text {
        x: 19; y: 0; width: 750; height: 14
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }

    // PTP Port Name field
    Text {
        x: 17; y: 24; width: 243; height: 14
        text: "PTP Port Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 266; y: 19; width: 502; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 14
            text: root.portName
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onEditingFinished: { root.portName = text; root.portNameEdited(text); }
        }
    }
    Canvas {
        id: spinCanvas
        x: 775; y: 19; width: 16; height: 16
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
        Connections { target: root; function onDarkChanged() { spinCanvas.requestPaint(); } }
    }

    // 20 initial port interval & timeout rows (y=48..428)
    Repeater {
        model: [
            "PTP Port Number:", "PTP Port Type:",
            "Initial Log Announce Interval:", "Initial Log Sync Interval:",
            "Initial Log pDelay Request Interval:", "Initial Log gPTP Capable Interval:",
            "Current Log Announce Interval:", "Current Log Sync Interval:",
            "Current Log pDelay Request Interval:", "Current Log gPTP Capable Interval:",
            "Remote Log Announce Interval:", "Remote Log Sync Interval:",
            "Remote Log pDelay Request Interval:", "Remote Log gPTP Capable Interval:",
            "Delay Mechanism:", "Announce Receipt Timeout:", "Sync Receipt Timeout:",
            "gPTP Capable Receipt Timeout:", "Allowed pDelay Lost Responses:", "Allowed Faults:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 48 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 48 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 7 port state capability flags (y=448..568)
    Repeater {
        model: [
            "Compute Mean Link Delay", "Compute Neighbor Rate Ratio",
            "AS Capable", "Measuring Delay",
            "Initial Compute Mean Link Delay", "Initial Compute Neighbor Rate Ratio", "Port Enabled"
        ]
        delegate: DisabledFlagRow {
            required property int index
            required property string modelData
            y: 448 + index * 20
            flagText: modelData
        }
    }

    // 6 link delay & version rows (y=588..688)
    Repeater {
        model: [
            "Mean Link Delay:", "Neighbor Rate Ratio:", "Port State:",
            "Mean Link Delay Threshold:", "Delay Asymmetry:", "Version:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 588 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 588 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 5 interleaved override flag/value pairs (y=708..888)
    Repeater {
        model: [
            { flag: "Overriding Log Announce Interval", lbl: "Log Announce Interval Override:" },
            { flag: "Overriding Log Sync Interval", lbl: "Log Sync Interval Override:" },
            { flag: "Overriding Log pDelay Request Interval", lbl: "Log pDelay Request Interval Override:" },
            { flag: "Overriding Log gPTP Capable Interval", lbl: "Log gPTP Capable Interval Override:" },
            { flag: "Overriding Port State", lbl: "Desired State:" }
        ]
        delegate: Item {
            required property int index
            required property var modelData
            DisabledFlagRow { y: 708 + index * 40; flagText: modelData.flag }
            Text {
                x: 17; y: 728 + index * 40; width: 243; height: 14; text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 728 + index * 40; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 4 compute override flags (y=908..968)
    Repeater {
        model: [
            "Overriding Compute Mean Link Delay",
            "Compute Mean Link Delay Override",
            "Overriding Compute Neighbor Rate Ratio",
            "Compute Neighbor Rate Ratio Override"
        ]
        delegate: DisabledFlagRow {
            required property int index
            required property string modelData
            y: 908 + index * 20
            flagText: modelData
        }
    }

    // Counters section (y=988)
    DisclosureArrow {
        x: 248; y: 988
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.countersExpanded = !root.countersExpanded }
    }
    Text {
        x: 267; y: 988; width: 100; height: 14; text: "Counters"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 267; y: 1008; width: 500; height: 14; text: root.noCountersText
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
        verticalAlignment: Text.AlignVCenter
    }

    // 32 PTP packet & entity-specific counter rows (y=1028..1648)
    Repeater {
        model: [
            "Received Syncs:", "Received One Step Syncs:", "Received FollowUps:",
            "Received pDelay Requests:", "Received pDelay Responses:", "Received pDelay Response FollowUps:",
            "Received Announces:", "Received Signals:", "Received Packet Discards:",
            "Received Delay Requests:", "Received Delay Responses:",
            "Sync Receipt Timeouts:", "Announce Receipt Timeouts:", "pDelay Requests Allowed Lost Exceeded:",
            "Transmitted Syncs:", "Transmitted One Step Syncs:", "Transmitted FollowUps:",
            "Transmitted pDelay Requests:", "Transmitted pDelay Responses:", "Transmitted pDelay Response FollowUps:",
            "Transmitted Announces:", "Transmitted Signals:",
            "Transmitted Delay Requests:", "Transmitted Delay Responses:",
            "Entity Specific 8:", "Entity Specific 7:", "Entity Specific 6:", "Entity Specific 5:",
            "Entity Specific 4:", "Entity Specific 3:", "Entity Specific 2:", "Entity Specific 1:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 1028 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 1028 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 6 bottom action buttons (y=1668..1798)
    Repeater {
        model: [
            { y: 1668, w: 111.5, lbl: "Refresh Counters", act: 0 },
            { y: 1694, w: 133.0, lbl: "Refresh PTP Port Info", act: 1 },
            { y: 1720, w: 110.0, lbl: "Set PTP Port Info", act: 2 },
            { y: 1746, w: 117.0, lbl: "Set Initial Intervals", act: 3 },
            { y: 1772, w: 129.0, lbl: "Set Remote Intervals", act: 4 },
            { y: 1798, w: 92.0, lbl: "Set Overrides", act: 5 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: 267; y: modelData.y; width: modelData.w; height: 20; radius: 5.5
            color: bMa.pressed ? root.ctrlPress : root.ctrlFill
            Text {
                anchors.centerIn: parent
                text: modelData.lbl
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
            }
            MouseArea {
                id: bMa
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (modelData.act === 0) root.refreshCountersClicked();
                    else if (modelData.act === 1) root.refreshPortInfoClicked();
                    else if (modelData.act === 2) root.setPortInfoClicked();
                    else if (modelData.act === 3) root.setInitialIntervalsClicked();
                    else if (modelData.act === 4) root.setRemoteIntervalsClicked();
                    else root.setOverridesClicked();
                }
            }
        }
    }
}

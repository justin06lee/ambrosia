import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACManagementPTPInstanceInfoViewController.nib (793x1014).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expanded: true
    property string titleText: "Unconfigured PTP Instance"
    property string instanceName: "placeholder"
    property string clockIdentity: "placeholder"

    signal refreshInfoClicked()
    signal setInfoClicked()
    signal instanceNameEdited(string value)

    implicitWidth: 793
    implicitHeight: 1014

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
    Canvas {
        id: disclCanvas
        x: 0; y: 0; width: 13; height: 13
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
        Connections { target: root; function onDarkChanged() { disclCanvas.requestPaint(); } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = !root.expanded }
    }
    Text {
        x: 19; y: 0; width: 750; height: 14
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }

    // PTP Instance Name field
    Text {
        x: 17; y: 24; width: 243; height: 14
        text: "PTP Instance Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 266; y: 19; width: 502; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 14
            text: root.instanceName
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onEditingFinished: { root.instanceName = text; root.instanceNameEdited(text); }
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

    // Clock Identity
    Text {
        x: 17; y: 48; width: 243; height: 14
        text: "Clock Identity:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 267; y: 48; width: 500; height: 14
        text: root.clockIdentity
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
        verticalAlignment: Text.AlignVCenter
    }

    // 6 instance capability flags (y=68..168)
    Repeater {
        model: [
            "PTP Instance Enabled", "Performance Monitoring Supported",
            "Performance Monitoring Enabled", "External Configuration Enabled",
            "Slave Only", "Grandmaster Capable"
        ]
        delegate: DisabledFlagRow {
            required property int index
            required property string modelData
            y: 68 + index * 20
            flagText: modelData
        }
    }

    // 8 local clock rows (y=188..328)
    Repeater {
        model: [
            "Priority 1:", "Priority 2:", "Domain Number:", "Clock Class:",
            "Clock Accuracy:", "Offset Scaled Log Variance:", "Time Source:", "Current UTC Offset:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 188 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 188 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 5 local timescale flags (y=348..428)
    Repeater {
        model: ["Leap 59 seconds", "Leap 61 Seconds", "Time Traceable", "Frequency Traceable", "PTP Timescale"]
        delegate: DisabledFlagRow {
            required property int index
            required property string modelData
            y: 348 + index * 20
            flagText: modelData
        }
    }

    // 9 grandmaster rows (y=448..608)
    Repeater {
        model: [
            "Grandmaster Clock Identity:", "Grandmaster Priority 1:", "Grandmaster Priority 2:",
            "Grandmaster Domain Number:", "Grandmaster Clock Class:", "Grandmaster Clock Accuracy:",
            "Grandmaster Offset Scaled Log Variance:", "Grandmaster Time Source:", "Grandmaster Current UTC Offset:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 448 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 448 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 5 grandmaster timescale flags (y=628..708)
    Repeater {
        model: [
            "Grandmaster Leap 59 seconds", "Grandmaster Leap 61 seconds",
            "Grandmaster Time Traceable", "Grandmaster Frequency Traceable", "Grandmaster PTP Timescale"
        ]
        delegate: DisabledFlagRow {
            required property int index
            required property string modelData
            y: 628 + index * 20
            flagText: modelData
        }
    }

    // 12 parent & synchronization history rows (y=728..948)
    Repeater {
        model: [
            "Parent Clock Identity:", "Parent Port Number:", "Steps Removed:",
            "Cumulative Rate Ratio:", "Grandmaster Timebase Indicator:", "Offset From Master:",
            "Last Grandmaster Phase Change:", "Last Grandmaster Frequency Change:",
            "Grandmaster Change Count:", "Time of Last Grandmaster Change Count:",
            "Time of Last Grandmaster Phase Change:", "Time of Last Grandmaster Frequency Change:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 728 + index * 20; width: 243; height: 14; text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 728 + index * 20; width: 500; height: 14; text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Bottom action buttons
    Rectangle {
        x: 267; y: 968; width: 155.5; height: 20; radius: 5.5
        color: refMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Refresh PTP Instance Info"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        MouseArea { id: refMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.refreshInfoClicked() }
    }
    Rectangle {
        x: 267; y: 994; width: 132.5; height: 20; radius: 5.5
        color: setMa.pressed ? root.ctrlPress : root.ctrlFill
        Text { anchors.centerIn: parent; text: "Set PTP Instance Info"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        MouseArea { id: setMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setInfoClicked() }
    }
}

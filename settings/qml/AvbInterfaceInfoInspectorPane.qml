import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACManagementAVBInterfaceInfoViewController.nib (793x768).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool expanded: true
    property bool countersExpanded: true
    property string titleText: "Unconfigured AVB Interface"
    property string interfaceName: "placeholder"
    property string macAddress: "placeholder"
    property string noCountersText: "AVB Interface has no counters"

    signal refreshCountersClicked()
    signal interfaceNameEdited(string value)

    implicitWidth: 793
    implicitHeight: 768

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

    // Header
    DisclosureArrow {
        x: 0; y: 0
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.expanded = !root.expanded }
    }
    Text {
        x: 19; y: 0; width: 750; height: 14
        text: root.titleText
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    // Interface Name field row
    Text {
        x: 17; y: 24; width: 243; height: 14
        text: "Interface Name:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 266; y: 19; width: 502; height: 24; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 5; width: parent.width - 12; height: 14
            text: root.interfaceName
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.fieldInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
            onEditingFinished: { root.interfaceName = text; root.interfaceNameEdited(text); }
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

    // MAC Address
    Text {
        x: 17; y: 48; width: 243; height: 14
        text: "MAC Address:"
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 267; y: 48; width: 500; height: 14
        text: root.macAddress
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
        verticalAlignment: Text.AlignVCenter
    }

    // 7 disabled checked capability flags
    Repeater {
        model: [
            "generalized Precision Time Protocol",
            "generalized Precision Time Protocol Grandmaster",
            "Stream Reservation Protocol",
            "Time Sensitive Streaming",
            "Scheduled Traffic",
            "Listen to self",
            "Listen to other self"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            x: 267; y: 68 + index * 20; width: 500; height: 14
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
                x: 19; y: 0; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.chkInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // 11 PTP / clock rows
    Repeater {
        model: [
            "Clock Identity:", "Priority 1:", "Clock Class:", "Offset Scaled Log Variance:",
            "Clock Accuracy:", "Priority 2:", "Domain Number:", "Log Sync Interval:",
            "Log Announce Interval:", "Log pDelay Interval:", "Port Number:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 208 + index * 20; width: 243; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 208 + index * 20; width: 500; height: 14
                text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Counters section
    DisclosureArrow {
        x: 248; y: 428
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.countersExpanded = !root.countersExpanded }
    }
    Text {
        x: 267; y: 428; width: 100; height: 14
        text: "Counters"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold
        color: root.labelInk; verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 267; y: 448; width: 500; height: 14
        text: root.noCountersText
        font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
        verticalAlignment: Text.AlignVCenter
    }

    // 14 counter rows
    Repeater {
        model: [
            "Link Up:", "Link Down:", "Transmitted Frames:", "Received Frames:",
            "Received CRC Errors:", "gPTP Grandmaster Changes:",
            "Entity Specific 8:", "Entity Specific 7:", "Entity Specific 6:", "Entity Specific 5:",
            "Entity Specific 4:", "Entity Specific 3:", "Entity Specific 2:", "Entity Specific 1:"
        ]
        delegate: Item {
            required property int index
            required property string modelData
            Text {
                x: 17; y: 468 + index * 20; width: 243; height: 14
                text: modelData
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.labelInk
                horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 267; y: 468 + index * 20; width: 500; height: 14
                text: "placeholder"
                font.family: Theme.uiFont; font.pixelSize: 11; color: root.valueInk
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Refresh Counters button
    Rectangle {
        x: 267; y: 748; width: 111.5; height: 20; radius: 5.5
        color: refMa.pressed ? root.ctrlPress : root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Refresh Counters"
            font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk
        }
        MouseArea { id: refMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.refreshCountersClicked() }
    }
}

import QtQuick
import Ambrosia

// AVB Audio Clock Domain & Counters section (AACManagementClockDomainInfoViewController-view-793x329, 793x336pt).
// Measured against macOS 27.3 Golden Gate AVB Audio Configuration AACManagementClockDomainInfoViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 793
    implicitHeight: 336
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool expanded: true
    property bool countersExpanded: true
    property string domainName: ""
    property int clockSourceIndex: 0
    readonly property var clockSources: ["No Value", "Internal", "IEEE 1722.1 Input Stream"]
    property string countersSummary: "Clock domain has no counters"
    property var counterValues: ({})

    signal refreshCountersRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color disabledLabel: dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#434141" : "#dbdbdb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevColor: dark ? "#7d7d7d" : "#969696"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component MiniSpinner: Canvas {
        id: spCan
        width: 16
        height: 16
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            var cx = 8, cy = 8;
            for (var i = 0; i < 8; i++) {
                var ang = i * Math.PI / 4 - Math.PI / 2;
                var alpha = 0.25 + 0.55 * (i / 7.0);
                ctx.strokeStyle = isDark
                    ? "rgba(180,180,180," + alpha.toFixed(2) + ")"
                    : "rgba(90,90,90," + alpha.toFixed(2) + ")";
                ctx.lineWidth = 1.6;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.moveTo(cx + Math.cos(ang) * 3.4, cy + Math.sin(ang) * 3.4);
                ctx.lineTo(cx + Math.cos(ang) * 6.8, cy + Math.sin(ang) * 6.8);
                ctx.stroke();
            }
        }
    }

    component DisclosureArrow: Canvas {
        id: dArr
        width: 13
        height: 13
        property color strokeColor: root.chevColor
        property bool open: false
        onStrokeColorChanged: requestPaint()
        onOpenChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.strokeStyle = strokeColor;
            ctx.lineWidth = 1.4;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.beginPath();
            if (!open) {
                ctx.moveTo(5.0, 2.5);
                ctx.lineTo(8.5, 6.0);
                ctx.lineTo(5.0, 9.5);
            } else {
                ctx.moveTo(3.0, 4.5);
                ctx.lineTo(6.5, 8.0);
                ctx.lineTo(10.0, 4.5);
            }
            ctx.stroke();
        }
    }

    // Top disclosure header
    DisclosureArrow { x: 0; y: 0; open: !root.expanded }
    Text {
        x: 19
        y: 0
        height: 13
        verticalAlignment: Text.AlignVCenter
        text: "Clock Domain:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.disabledLabel
    }
    MouseArea {
        x: 0; y: 0; width: 140; height: 15
        onClicked: root.expanded = !root.expanded
    }

    Item {
        visible: root.expanded
        anchors.fill: parent

        Text {
            x: 19
            y: 24
            width: 242
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Clock Domain Name:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.disabledLabel
        }

        Rectangle {
            x: 266
            y: 19
            width: 502
            height: 24
            radius: 5
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.domainName
                onTextChanged: root.domainName = text
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.primaryText
                clip: true
            }
        }
        MiniSpinner { x: 775; y: 19 }

        Text {
            x: 19
            y: 53
            width: 242
            height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: "Clock Source:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        Rectangle {
            x: 267
            y: 50
            width: 500
            height: 20
            radius: 5
            color: root.btnFill

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: root.clockSources[root.clockSourceIndex]
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.btnText
            }

            Canvas {
                id: csChev
                x: parent.width - 15
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 12
                property color strokeColor: root.btnText
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = strokeColor;
                    ctx.lineWidth = 1.25;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(1.5, 4.5);
                    ctx.lineTo(4.0, 2.0);
                    ctx.lineTo(6.5, 4.5);
                    ctx.moveTo(1.5, 7.5);
                    ctx.lineTo(4.0, 10.0);
                    ctx.lineTo(6.5, 7.5);
                    ctx.stroke();
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.clockSourceIndex = (root.clockSourceIndex + 1) % root.clockSources.length
            }
        }
        MiniSpinner { x: 775; y: 48 }

        // Nested Counters disclosure
        DisclosureArrow { x: 248; y: 76; open: !root.countersExpanded }
        Text {
            x: 267
            y: 76
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Counters"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.disabledLabel
        }
        MouseArea {
            x: 248; y: 74; width: 90; height: 18
            onClicked: root.countersExpanded = !root.countersExpanded
        }

        Text {
            x: 267
            y: 96
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.countersSummary
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        Repeater {
            model: [
                "Locked:",
                "Unlocked:",
                "Entity Specific 8:",
                "Entity Specific 7:",
                "Entity Specific 6:",
                "Entity Specific 5:",
                "Entity Specific 4:",
                "Entity Specific 3:",
                "Entity Specific 2:",
                "Entity Specific 1:"
            ]
            delegate: Text {
                x: 19
                y: 116 + index * 20
                width: 242
                height: 14
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                text: modelData
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.disabledLabel
            }
        }

        Rectangle {
            x: 267
            y: 316
            width: 111.5
            height: 20
            radius: 5
            color: refMa.pressed ? root.btnPress : root.btnFill

            Text {
                anchors.centerIn: parent
                text: "Refresh Counters"
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.btnText
            }

            MouseArea {
                id: refMa
                anchors.fill: parent
                onClicked: root.refreshCountersRequested()
            }
        }
    }
}

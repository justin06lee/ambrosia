// SafariPrivacyReportPopover.qml — macOS 27.3 Safari Privacy Report popover
// Nib: Safari.framework/PrivacyReportPopover.nib (320x437)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 437
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string countBadge: "0"
    property string domainText: "example.com"
    property string bodyText: "No trackers prevented from profiling you"
    property bool trackingPreventionEnabled: false

    signal infoClicked()
    signal turnOnClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryTextColor: dark ? "#d2d2d2" : "#404040"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color infoColor: dark ? "#9c9b9b" : "#7f7f7f"

    color: bgColor

    // Top summary header (0..74)
    Item {
        x: 12; y: 24; width: 40; height: 26
        clip: true
        Text {
            x: 2; y: -1
            text: root.matchNib ? "Label - do not localize" : root.countBadge
            font.family: "DIN Condensed"
            font.pixelSize: 29
            font.weight: Font.Bold
            color: root.labelColor
        }
    }

    Text {
        x: 62; y: 16; width: 222
        text: root.matchNib ? "domain - do not localize" : root.domainText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
        elide: Text.ElideRight
    }

    Text {
        x: 62; y: 34; width: 222
        text: root.matchNib ? "Body text - do not localize" : root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        elide: Text.ElideRight
    }

    // Circular (i) info button
    Canvas {
        id: infoIcon
        x: 292; y: 12.5; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.infoColor
            ctx.fillStyle = root.infoColor
            ctx.lineWidth = 1.15
            ctx.beginPath()
            ctx.arc(8.0, 8.0, 6.2, 0, Math.PI * 2)
            ctx.stroke()

            // Dot of 'i'
            ctx.beginPath()
            ctx.arc(8.0, 5.1, 0.85, 0, Math.PI * 2)
            ctx.fill()

            // Stem of 'i'
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(8.0, 7.4)
            ctx.lineTo(8.0, 11.3)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { infoIcon.requestPaint() }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.infoClicked()
        }
    }

    // Tracking prevention prompt
    Text {
        x: 30; y: 90; width: 260
        horizontalAlignment: Text.AlignHCenter
        text: "Turn On Cross-Site Tracking Prevention"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 30; y: 108; width: 260
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "Safari can protect your privacy by identifying trackers and preventing them from following you across websites."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryTextColor
    }

    Rectangle {
        x: 110; y: 165; width: 100; height: 24; radius: 6
        color: turnOnMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Turn On"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: turnOnMa
            anchors.fill: parent
            onClicked: root.turnOnClicked()
        }
    }

    // Horizontal divider
    Rectangle {
        x: 0; y: 215.5; width: parent.width; height: 1
        color: root.ruleColor
    }
}

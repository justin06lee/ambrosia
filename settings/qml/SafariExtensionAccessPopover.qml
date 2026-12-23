// SafariExtensionAccessPopover.qml — macOS 27.3 Safari Extension Per-Site Access popover
// Nib: Safari.framework/ExtensionPerSiteAccessPopoverView.nib (290x377)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 290
    implicitHeight: 377
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string extensionName: "Extension"
    property string websiteHost: "example.com"
    property bool websitesExpanded: false

    signal allowOneDayClicked()
    signal allowThisWebsiteClicked()
    signal allowEveryWebsiteClicked()
    signal denyClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color chevColor: dark ? "#808080" : "#bfbfbf"

    color: bgColor

    component FullButton: Rectangle {
        property string label: ""
        signal clicked()
        x: 15; width: 260; height: 24; radius: 6
        color: ma.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            width: parent.width - 16
            horizontalAlignment: Text.AlignHCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
            elide: Text.ElideRight
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 15; y: 15; width: 260
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "<Do Not Localize> The extension \u201CName\u201D would like to read and alter webpages, and see your browsing history on Website. <Do Not Localize> "
              : "The extension \u201C" + root.extensionName + "\u201D would like to read and alter webpages, and see your browsing history on " + root.websiteHost + "."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 15; y: 87; width: 260
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "<Do Not Localize> This includes sensitive information from webpages, including passwords, phone numbers, and credit cards.\n\nYou can change this later in Safari Websites preferences. <Do Not Localize> "
              : "This includes sensitive information from webpages, including passwords, phone numbers, and credit cards.\n\nYou can change this later in Safari Websites preferences."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.labelColor
    }

    Rectangle {
        x: 15; y: 199.5; width: 260; height: 1
        color: root.ruleColor
    }

    Item {
        x: 15; y: 209; width: 260; height: 16
        Canvas {
            id: discChev
            x: 0; y: 2; width: 13; height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.websitesExpanded) {
                    ctx.moveTo(3.0, 4.2)
                    ctx.lineTo(6.5, 7.8)
                    ctx.lineTo(10.0, 4.2)
                } else {
                    ctx.moveTo(4.5, 2.5)
                    ctx.lineTo(8.2, 6.0)
                    ctx.lineTo(4.5, 9.5)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { discChev.requestPaint() }
                function onWebsitesExpandedChanged() { discChev.requestPaint() }
            }
        }
        Text {
            x: 21; y: 0
            text: "Websites Requested"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.websitesExpanded = !root.websitesExpanded
        }
    }

    Rectangle {
        x: 15; y: 232.5; width: 260; height: 1
        color: root.ruleColor
    }

    FullButton {
        y: 242
        label: "Allow for One Day"
        onClicked: root.allowOneDayClicked()
    }
    FullButton {
        y: 274
        label: root.matchNib ? "<Do Not Localize> Always on This\u2026" : "Always Allow on This Website"
        onClicked: root.allowThisWebsiteClicked()
    }
    FullButton {
        y: 306
        label: root.matchNib ? "<Do Not Localize> Always on Every\u2026" : "Always Allow on Every Website"
        onClicked: root.allowEveryWebsiteClicked()
    }
    FullButton {
        y: 338
        label: "Deny"
        onClicked: root.denyClicked()
    }
}

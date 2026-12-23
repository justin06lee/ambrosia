// SafariWebExtensionPermissionsSheet.qml — macOS 27.3 Safari Web Extension Website Permissions editor
// Nib: Safari.framework/WebExtensionWebsitePermissionsEditor.nib (375x375)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 375
    implicitHeight: 375
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string extensionName: "Extension"
    property string otherWebsitesPolicy: "Ask"
    property var websites: []

    signal otherPolicyClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color emptyColor: dark ? "#808080" : "#8c8c8c"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"

    color: bgColor

    Text {
        x: 20; y: 20; width: 335
        wrapMode: Text.WordWrap
        text: root.matchNib
              ? "<Do Not Localize> Allow the extension \u201C%@\u201D to read and alter websites you visit and see your browsing history with the settings below:"
              : "Allow the extension \u201C" + root.extensionName + "\u201D to read and alter websites you visit and see your browsing history with the settings below:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    // Bordered website list well
    Rectangle {
        x: 20; y: 76; width: 335; height: 168
        color: root.tableBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: root.tableFill
            Text {
                anchors.centerIn: parent
                visible: root.matchNib || root.websites.length === 0
                text: "No Websites"
                font.family: Theme.uiFont
                font.pixelSize: 15
                color: root.emptyColor
            }
        }
    }

    Text {
        x: 162.5; y: 256; width: 118
        text: "For other websites:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 287; y: 252; width: 68; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill
        Text {
            visible: !root.matchNib
            anchors.verticalCenter: parent.verticalCenter
            x: 8; width: parent.width - 24
            text: root.otherWebsitesPolicy
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 17; y: 5; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2)
                ctx.lineTo(6.0, 2.2)
                ctx.lineTo(9.0, 5.2)
                ctx.moveTo(3.0, 8.8)
                ctx.lineTo(6.0, 11.8)
                ctx.lineTo(9.0, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.otherPolicyClicked()
        }
    }

    Text {
        x: 60; y: 281; width: 295
        wrapMode: Text.WordWrap
        text: "Allowing other websites permits this extension to read and alter every webpage you visit, and see all your browsing history."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Rectangle {
        x: 299; y: 331; width: 56; height: 24; radius: 6
        color: doneMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: doneMa
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}

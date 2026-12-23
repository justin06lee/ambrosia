// SafariBookmarksHistoryPane.qml — macOS 27.3 Safari Bookmarks & History browser view
// Nib: Safari.framework/BookmarksViewController.nib (796x493)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 796
    implicitHeight: 493
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string heading: "Bookmarks/History"
    property string actionLabel: "Button"
    property string searchQuery: ""

    signal actionClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#303030" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color searchFill: dark ? "#161616" : "#ffffff"
    readonly property color searchBorder: dark ? "#333333" : "#d9d9d9"
    readonly property color searchPlaceholder: dark ? "#9e9e9e" : "#767676"
    readonly property color hdrRuleColor: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRuleColor: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrDivColor: dark ? "#424242" : "#e5e5e5"
    readonly property color colSepColor: "#f8f8f8"

    color: bgColor

    // Title
    Text {
        x: 18; y: 11; width: 340
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 32
        font.weight: Font.Bold
        color: root.labelColor
    }

    // Top-right action button
    Rectangle {
        x: 558.5; y: 18; width: 64.5; height: 24; radius: 6
        color: actMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.actionLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: actMa
            anchors.fill: parent
            onClicked: root.actionClicked()
        }
    }

    // Top-right Search pill (outer-1pt rim)
    Rectangle {
        x: 630; y: 17; width: 147; height: 26; radius: 13
        color: root.searchBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 12
            color: root.searchFill
            Canvas {
                id: magIcon
                x: 8; y: 5.5; width: 13; height: 13
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.searchPlaceholder
                    ctx.lineWidth = 1.35
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.arc(5.5, 5.5, 4.1, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(8.6, 8.6)
                    ctx.lineTo(11.6, 11.6)
                    ctx.stroke()
                }
                Connections { target: root; function onDarkChanged() { magIcon.requestPaint() } }
            }
            TextInput {
                id: searchInput
                x: 24; y: 0; width: parent.width - 32; height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                text: root.searchQuery
                onTextEdited: root.searchQuery = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
                clip: true
            }
            Text {
                x: 24; anchors.verticalCenter: parent.verticalCenter
                visible: searchInput.text.length === 0
                text: "Search"
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.searchPlaceholder
            }
        }
    }

    // Table header row (y=61..89)
    Text {
        x: 47; y: 69; width: 140
        text: "Website"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }
    Text {
        x: 348; y: 69; width: 120
        text: "Folder"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }
    Text {
        x: 509; y: 69; width: 140
        text: "Address"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelColor
    }

    // Header vertical dividers
    Rectangle { x: 342.5; y: 67.5; width: 1; height: 15; color: root.hdrDivColor }
    Rectangle { x: 503.0; y: 67.5; width: 1; height: 15; color: root.hdrDivColor }
    Rectangle { x: 768.5; y: 67.5; width: 1; height: 15; color: root.hdrDivColor }

    // Header bottom rule + 0.5pt sub-rule (plus corner view continuation)
    Rectangle { x: 18; y: 88; width: 761; height: 1; color: root.hdrRuleColor }
    Rectangle { x: 779; y: 88; width: 17; height: 1; color: root.dark ? "#343434" : "#e5e5e5" }
    Rectangle { x: 18; y: 89; width: 778; height: 0.5; color: root.hdrSubRuleColor }

    // Outline vertical separator strips
    Rectangle { x: 27.0;  y: 89; width: 1; height: 404; color: root.colSepColor }
    Rectangle { x: 342.5; y: 89; width: 1; height: 404; visible: root.dark; color: root.colSepColor }
    Rectangle { x: 503.0; y: 89; width: 1; height: 404; visible: root.dark; color: root.colSepColor }
}

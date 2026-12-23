// macOS 27.3 Golden Gate System Settings ▸ Network ▸ Wi-Fi ▸ Advanced Options pane.
// Pixel-matched against macOS 27.3 AirPortOptionsTabView (613×388 pt) in Dark & Light.
import QtQuick
import QtQuick.Controls
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 613
    implicitHeight: 388
    width: implicitWidth
    height: implicitHeight

    property bool rememberJoined: true
    property bool showLegacy: true
    property bool authChangeNetworks: false
    property bool authToggleWifi: false
    property string macAddress: "00:00:00:00:00:00"
    property var networks: []
    property int selectedIndex: -1

    signal addNetworkRequested()
    signal removeNetworkRequested(int index)

    property bool showAutoOrderNote: false
    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#dedddd" : "#272727"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrVLine: dark ? "#444444" : "#e5e5e5"
    readonly property color pillFill: dark ? "#353333" : "#ebebeb"
    readonly property color pillSep: dark ? "#646363" : "#b4b4b4"
    readonly property color chkCheckedFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkUncheckedFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 62
        y: 19
        text: "Known Networks:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Known Networks table (x:62 y:45 w:489 h:141)
    Rectangle {
        id: tableBox
        x: 62
        y: 45
        width: 489
        height: 141
        color: root.tblFill
        border.color: root.tblBorder
        border.width: 1

        // Header bottom line + Dark 0.5pt shadow
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.hdrLine
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }

        // Column vertical dividers at table-relative x = 158, 311, 374, 437
        Repeater {
            model: [158, 311, 374, 437]
            Rectangle {
                required property int modelData
                x: modelData
                y: 7.5
                width: 1
                height: 14.5
                color: root.hdrVLine
            }
        }

        Text {
            x: 11
            y: 8
            text: "Network Name"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 164
            y: 8
            text: "Security"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 317
            y: 8
            text: "Auto-Join"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 380
            y: 8
            text: "Hidden"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 443
            y: 8
            width: 44
            elide: Text.ElideRight
            text: "Shareable"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.networks
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : (index % 2 === 1 ? (root.dark ? "#292929" : "#f4f5f5") : "transparent")
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Segmented + | - pill (x:62 y:194 w:42 h:24)
    Rectangle {
        id: segPill
        x: 62
        y: 194
        width: 42
        height: 24
        radius: 6
        color: root.pillFill

        // Center divider x=21 (abs x=83)
        Rectangle {
            x: 21
            y: 5
            width: 1
            height: 14
            color: root.pillSep
        }

        // Plus icon (abs x=67.5..78 y=200.5..211 -> rel x=5.5..16 y=6.5..17)
        Canvas {
            id: plusCanvas
            x: 0
            y: 0
            width: 21
            height: 24
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.dark ? "#dfdfdf" : "#232323"
                ctx.fillRect(5.5, 11.0, 10.5, 1.5)
                ctx.fillRect(10.0, 6.5, 1.5, 10.5)
            }
            Connections {
                target: root
                function onDarkChanged() { plusCanvas.requestPaint() }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.addNetworkRequested()
            }
        }

        // Minus icon (abs x=88.5..99 y=205..206.5 -> rel x=5.5..16 y=11..12.5)
        Canvas {
            id: minusCanvas
            x: 21
            y: 0
            width: 21
            height: 24
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var enabled = root.selectedIndex >= 0
                ctx.fillStyle = enabled
                    ? (root.dark ? "#dfdfdf" : "#232323")
                    : (root.dark ? "#636363" : "#a8a8a8")
                ctx.fillRect(5.5, 11.0, 10.5, 1.5)
            }
            Connections {
                target: root
                function onDarkChanged() { minusCanvas.requestPaint() }
                function onSelectedIndexChanged() { minusCanvas.requestPaint() }
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.selectedIndex >= 0
                onClicked: root.removeNetworkRequested(root.selectedIndex)
            }
        }
    }

    Text {
        visible: root.showAutoOrderNote
        x: 112
        y: 200
        text: "Preferred order is configured automatically."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
    }

    component CheckRow: Item {
        id: rowItem
        property bool checked: false
        property string label: ""
        signal toggled(bool value)
        height: 16
        width: 400

        Rectangle {
            id: box
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: rowItem.checked ? root.chkCheckedFill : root.chkUncheckedFill

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: rowItem.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.9
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { tickCanvas.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: rowItem.label
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                rowItem.checked = !rowItem.checked
                rowItem.toggled(rowItem.checked)
            }
        }
    }

    CheckRow {
        x: 62
        y: 230
        checked: root.rememberJoined
        label: "Remember networks this computer has joined"
        onToggled: function(v) { root.rememberJoined = v }
    }

    CheckRow {
        x: 62
        y: 254
        checked: root.showLegacy
        label: "Show legacy networks and options"
        onToggled: function(v) { root.showLegacy = v }
    }

    Text {
        x: 62
        y: 279
        text: "Require administrator authorization to:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    CheckRow {
        x: 76
        y: 302
        checked: root.authChangeNetworks
        label: "Change networks"
        onToggled: function(v) { root.authChangeNetworks = v }
    }

    CheckRow {
        x: 76
        y: 324
        checked: root.authToggleWifi
        label: "Turn Wi-Fi on or off"
        onToggled: function(v) { root.authToggleWifi = v }
    }

    Text {
        x: 62
        y: 352
        text: "Wi-Fi MAC Address:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 192
        y: 352
        text: root.macAddress
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}

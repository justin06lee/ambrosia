// macOS 27.3 Golden Gate Automator Rename Finder Items Add Date/Time tab pane — pixel-matched to
// RenameFinderItems main.nib Add Date tab (460x80) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var dateTypes: ["Created", "Modified", "Current"]
    property int dateTypeIndex: 0
    property var whereModes: ["Before name", "After name"]
    property int whereIndex: 1
    property var nameSeparators: ["Space", "Dash", "Underscore", "Nothing"]
    property int nameSeparatorIndex: 0
    property var formats: ["Seconds from Midnight", "Year Month Day", "Month Day Year", "Day Month Year"]
    property int formatIndex: 2
    property var dateSeparators: ["Forward Slash", "Dash", "Period", "Underscore", "Nothing"]
    property int dateSeparatorIndex: 0
    property bool useLeadingZeros: false
    property bool dateSeparatorEnabled: false
    property bool leadingZerosEnabled: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // Left column labels
    Text {
        x: 2.5; y: 5.5; text: "Date/Time:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"; renderType: Text.QtRendering
    }
    Text {
        x: 21.5; y: 33.5; text: "Where:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"; renderType: Text.QtRendering
    }
    Text {
        x: 4.5; y: 61.5; text: "Separator:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"; renderType: Text.QtRendering
    }

    // Right column labels
    Text {
        x: 228; y: 5.5; text: "Format:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"; renderType: Text.QtRendering
    }
    Text {
        x: 213.5; y: 33.5; text: "Separator:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"; renderType: Text.QtRendering
    }

    // Left popups
    Repeater {
        model: [
            { y: 2, prop: "dateTypeIndex", list: "dateTypes" },
            { y: 30, prop: "whereIndex", list: "whereModes" },
            { y: 58, prop: "nameSeparatorIndex", list: "nameSeparators" }
        ]
        delegate: Rectangle {
            required property var modelData
            x: 67.5; y: modelData.y; width: 114; height: 20; radius: 5
            color: lMa.pressed ? (root.dk ? "#474646" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef")

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root[modelData.list][root[modelData.prop]] || ""
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.dk ? "#e5e5e5" : "#303030"; renderType: Text.QtRendering
            }

            Canvas {
                id: lChev
                x: parent.width - 17; y: 4.5; width: 10; height: 11
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"
                    ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                    ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                    ctx.stroke()
                }
                Connections { target: root; function onDkChanged() { lChev.requestPaint() } }
            }

            MouseArea {
                id: lMa; anchors.fill: parent
                onClicked: root[modelData.prop] = (root[modelData.prop] + 1) % root[modelData.list].length
            }
        }
    }

    // Right popups
    Repeater {
        model: [
            { y: 2, prop: "formatIndex", list: "formats", activeKey: "" },
            { y: 30, prop: "dateSeparatorIndex", list: "dateSeparators", activeKey: "dateSeparatorEnabled" }
        ]
        delegate: Rectangle {
            required property var modelData
            readonly property bool active: modelData.activeKey === "" ? true : !!root[modelData.activeKey]
            x: 276.5; y: modelData.y; width: 161.5; height: 20; radius: 5
            color: !active
                ? (root.dk ? "#302f2f" : "#f7f7f7")
                : (rMa.pressed ? (root.dk ? "#474646" : "#e2e2e2") : (root.dk ? "#3b3a3a" : "#efefef"))

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root[modelData.list][root[modelData.prop]] || ""
                font.family: Theme.uiFont; font.pixelSize: 11
                color: active ? (root.dk ? "#e5e5e5" : "#303030") : (root.dk ? "#706f6f" : "#9e9e9e")
                renderType: Text.QtRendering
            }

            Canvas {
                id: rChev
                x: parent.width - 17; y: 4.5; width: 10; height: 11
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = active ? (root.dk ? "#d8d8d8" : "#303030") : (root.dk ? "#6f6e6e" : "#9a9a9a")
                    ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                    ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { rChev.requestPaint() }
                    function onDateSeparatorEnabledChanged() { rChev.requestPaint() }
                }
            }

            MouseArea {
                id: rMa; anchors.fill: parent
                enabled: active
                onClicked: root[modelData.prop] = (root[modelData.prop] + 1) % root[modelData.list].length
            }
        }
    }

    // Use Leading Zeros checkbox
    Item {
        x: 276.5
        y: 58
        width: 140
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: !root.leadingZerosEnabled
                ? (root.dk ? "#343232" : "#f5f5f5")
                : (root.useLeadingZeros ? (root.dk ? "#4c4b4b" : "#e2e2e2") : (root.dk ? "#403f3f" : "#ebebeb"))
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Use Leading Zeros"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.leadingZerosEnabled ? (root.dk ? "#e5e5e5" : "#262626") : (root.dk ? "#706f6f" : "#9e9e9e")
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.leadingZerosEnabled
            onClicked: root.useLeadingZeros = !root.useLeadingZeros
        }
    }
}

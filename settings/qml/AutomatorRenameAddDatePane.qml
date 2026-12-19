// macOS 26 Automator Rename Finder Items Add Date/Time tab pane — pixel-matched to
// RenameFinderItems main-AddDate_t0i0-460x74 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 460
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var dateTypes: ["Created", "Modified", "Current"]
    property int dateTypeIndex: 0
    property var whereModes: ["Before name", "After name"]
    property int whereIndex: 0
    property var nameSeparators: ["Space", "Dash", "Underscore", "Nothing"]
    property int nameSeparatorIndex: 0
    property var formats: ["Seconds from Midnight", "Year Month Day", "Month Day Year", "Day Month Year"]
    property int formatIndex: 0
    property var dateSeparators: ["Forward Slash", "Dash", "Period", "Underscore", "Nothing"]
    property int dateSeparatorIndex: 0
    property bool useLeadingZeros: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Left column labels
    Text {
        x: 2.5; y: -0.5; text: "Date/Time:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Text {
        x: 21.5; y: 27.5; text: "Where:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Text {
        x: 4.5; y: 55.5; text: "Separator:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }

    // Right column labels
    Text {
        x: 228; y: -0.5; text: "Format:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Text {
        x: 213.5; y: 27.5; text: "Separator:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }

    // Left popups
    Repeater {
        model: [
            { y: -4, prop: "dateTypeIndex", list: "dateTypes" },
            { y: 24, prop: "whereIndex", list: "whereModes" },
            { y: 52, prop: "nameSeparatorIndex", list: "nameSeparators" }
        ]
        delegate: Rectangle {
            required property var modelData
            x: 67.5; y: modelData.y; width: 114; height: 20; radius: 5
            color: lMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root[modelData.list][root[modelData.prop]] || ""
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.dk ? "#dfdfdf" : "#232323"; renderType: Text.QtRendering
            }

            Canvas {
                id: lChev
                x: parent.width - 17; y: 4.5; width: 10; height: 11
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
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
            { y: -4, prop: "formatIndex", list: "formats" },
            { y: 24, prop: "dateSeparatorIndex", list: "dateSeparators" }
        ]
        delegate: Rectangle {
            required property var modelData
            x: 276.5; y: modelData.y; width: 161.5; height: 20; radius: 5
            color: rMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

            Text {
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: root[modelData.list][root[modelData.prop]] || ""
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.dk ? "#dfdfdf" : "#232323"; renderType: Text.QtRendering
            }

            Canvas {
                id: rChev
                x: parent.width - 17; y: 4.5; width: 10; height: 11
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
                    ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                    ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                    ctx.stroke()
                }
                Connections { target: root; function onDkChanged() { rChev.requestPaint() } }
            }

            MouseArea {
                id: rMa; anchors.fill: parent
                onClicked: root[modelData.prop] = (root[modelData.prop] + 1) % root[modelData.list].length
            }
        }
    }

    // Use Leading Zeros checkbox
    Item {
        x: 276.5
        y: 52
        width: 140
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.useLeadingZeros ? Theme.accent : (root.dk ? "#3d3d3d" : "#ebebeb")
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Use Leading Zeros"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.useLeadingZeros = !root.useLeadingZeros
        }
    }
}

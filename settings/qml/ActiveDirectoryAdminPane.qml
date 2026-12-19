// macOS 26 Directory Utility Active Directory Administrative tab pane — pixel-matched to
// ADSPanel-Administrative_t0i2-518x204 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 518
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property bool preferDomainServer: false
    property string domainServer: ""
    property bool allowAdminBy: false
    property var adminGroups: []
    property int selectedGroupIndex: -1
    property bool allowAnyForestDomain: false

    signal addGroupRequested()
    signal removeGroupRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Row 1: Prefer this domain server checkbox + field
    Item {
        x: 20
        y: 14
        width: 190
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.preferDomainServer
                ? Theme.accent
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: cb1Tick
                anchors.fill: parent
                visible: root.preferDomainServer
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onPreferDomainServerChanged() { cb1Tick.requestPaint() }
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Prefer this domain server:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.preferDomainServer = !root.preferDomainServer
        }
    }

    Rectangle {
        x: 230
        y: 9
        width: 269
        height: 26
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            visible: root.domainServer.length === 0
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: "server.domain.forest.example.com"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#9f9f9f" : "#808080"
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.domainServer
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.domainServer = text
        }
    }

    Text {
        x: 231
        y: 39
        text: "This domain server will be used when available."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Bold
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Row 2: Allow administration by checkbox + group list + +/- segmented control
    Item {
        x: 20
        y: 61
        width: 180
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.allowAdminBy
                ? Theme.accent
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: cb2Tick
                anchors.fill: parent
                visible: root.allowAdminBy
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onAllowAdminByChanged() { cb2Tick.requestPaint() }
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Allow administration by:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowAdminBy = !root.allowAdminBy
        }
    }

    Rectangle {
        x: 241
        y: 89
        width: 247
        height: 19
        radius: 6
        color: root.dk ? "#2d2d2d" : "#f4f5f5"

        Text {
            visible: root.adminGroups.length > 0
            x: 8
            width: parent.width - 16
            anchors.verticalCenter: parent.verticalCenter
            text: root.adminGroups.length > 0 ? String(root.adminGroups[0]) : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }
    }

    Canvas {
        id: segCanvas
        x: 231
        y: 118
        width: 45
        height: 20
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var g = ctx.createLinearGradient(0, 0, 0, height)
            if (root.dk) {
                g.addColorStop(0.0, "#4b4b4b")
                g.addColorStop(1.0, "#414141")
            } else {
                g.addColorStop(0.0, "#fafafa")
                g.addColorStop(1.0, "#f5f5f5")
            }
            ctx.fillStyle = g
            ctx.fillRect(0.5, 0.5, width - 1, height - 1)
            ctx.strokeStyle = root.dk ? "#646464" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Center vertical divider
            ctx.fillStyle = root.dk ? "#909090" : "#b4b4b4"
            ctx.fillRect(22, 1, 1, height - 2)
            // Plus glyph
            ctx.fillStyle = root.dk ? "#e7e7e7" : "#313131"
            ctx.fillRect(6.5, 9.5, 10, 1)
            ctx.fillRect(11.0, 5.0, 1, 10)
            // Minus glyph
            ctx.fillRect(28.5, 9.5, 10, 1)
        }
        Connections {
            target: root
            function onDkChanged() { segCanvas.requestPaint() }
        }

        MouseArea {
            x: 0; y: 0; width: 22; height: parent.height
            onClicked: root.addGroupRequested()
        }
        MouseArea {
            x: 23; y: 0; width: 22; height: parent.height
            onClicked: root.removeGroupRequested(root.selectedGroupIndex)
        }
    }

    Text {
        x: 296
        y: 119
        width: 215
        text: "All members of these groups will have\nadministrator privileges on this\ncomputer."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Bold
        lineHeight: 13.5
        lineHeightMode: Text.FixedHeight
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Row 3: Allow authentication from any domain in the forest
    Item {
        x: 20
        y: 168
        width: 340
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 5
            color: root.allowAnyForestDomain
                ? Theme.accent
                : (root.dk ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: cb3Tick
                anchors.fill: parent
                visible: root.allowAnyForestDomain
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(12.1, 4.9)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onAllowAnyForestDomainChanged() { cb3Tick.requestPaint() }
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Allow authentication from any domain in the forest"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowAnyForestDomain = !root.allowAnyForestDomain
        }
    }
}

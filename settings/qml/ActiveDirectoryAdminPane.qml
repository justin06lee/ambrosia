// macOS 27.3 Directory Utility Active Directory Administrative tab pane — pixel-matched to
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
    property alias dark: root.dk
    property bool matchNib: false
    property bool preferDomainServer: false
    property string domainServer: ""
    property bool allowAdminBy: false
    property bool segEnabled: !matchNib
    property var adminGroups: []
    property int selectedGroupIndex: -1
    property bool allowAnyForestDomain: false

    signal addGroupRequested()
    signal removeGroupRequested(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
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
                ? "#017aff"
                : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cb1Tick
                anchors.fill: parent
                visible: root.preferDomainServer
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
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
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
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
        radius: 7.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        Text {
            visible: root.domainServer.length === 0
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: "server.domain.forest.example.com"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#a8a8a8" : "#808080"
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.domainServer
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#fbfbfb" : "#050505"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.domainServer = text
        }
    }

    Text {
        x: 231
        y: 39
        text: "This domain server will be used when available."
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 10 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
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
                ? "#017aff"
                : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cb2Tick
                anchors.fill: parent
                visible: root.allowAdminBy
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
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
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowAdminBy = !root.allowAdminBy
        }
    }

    // Admin groups list table interior (231, 60, 267×50)
    Rectangle {
        x: 231
        y: 60
        width: 267
        height: 50
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 241
        y: 89
        width: 247
        height: 19
        radius: 6
        color: root.dk ? "#2c2c2c" : "#f4f5f5"

        Text {
            visible: root.adminGroups.length > 0
            x: 8
            width: parent.width - 16
            anchors.verticalCenter: parent.verticalCenter
            text: root.adminGroups.length > 0 ? String(root.adminGroups[0]) : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }
    }

    Canvas {
        id: segCanvas
        x: 231
        y: 118
        width: 45
        height: 20
        property bool active: root.segEnabled
        property bool canRemove: root.selectedGroupIndex >= 0
        onActiveChanged: requestPaint()
        onCanRemoveChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 0, 0, height)
            if (root.dk) {
                g.addColorStop(0.0, active ? "#454343" : "#3a3939")
                g.addColorStop(1.0, active ? "#3f3d3d" : "#363535")
            } else {
                g.addColorStop(0.0, active ? "#fafafa" : "#fcfcfc")
                g.addColorStop(1.0, active ? "#f5f5f5" : "#f9f9f9")
            }
            ctx.fillStyle = g
            ctx.fillRect(0.5, 0.5, width - 1, height - 1)
            ctx.strokeStyle = root.dk ? (active ? "#5b5959" : "#484747") : (active ? "#b4b4b4" : "#dadada")
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            // Center vertical divider
            ctx.fillStyle = root.dk ? (active ? "#848383" : "#646363") : (active ? "#b4b4b4" : "#c6c6c6")
            ctx.fillRect(22, 1, 1, height - 2)
            // Plus glyph
            ctx.fillStyle = root.dk ? (active ? "#e7e7e7" : "#807f7f") : (active ? "#313131" : "#989898")
            ctx.fillRect(6.5, 9.5, 10, 1)
            ctx.fillRect(11.0, 5.0, 1, 10)
            // Minus glyph
            ctx.fillStyle = root.dk ? (canRemove ? "#e7e7e7" : "#807f7f") : (canRemove ? "#313131" : "#989898")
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
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 10 })
        lineHeight: 13.5
        lineHeightMode: Text.FixedHeight
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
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
                ? "#017aff"
                : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cb3Tick
                anchors.fill: parent
                visible: root.allowAnyForestDomain
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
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
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowAnyForestDomain = !root.allowAnyForestDomain
        }
    }
}

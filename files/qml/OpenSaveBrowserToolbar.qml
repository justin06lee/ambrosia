import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 800
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var locations: matchNib ? ["populate me"] : ["Documents", "Desktop", "Downloads", "Home"]
    property int locationIndex: 0
    property bool expanded: true
    property string searchQuery: ""

    signal backClicked()
    signal forwardClicked()
    signal viewMenuClicked()
    signal groupMenuClicked()
    signal toggleExpandedClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color whereInk: dark ? "#d2d2d2" : "#404040"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color glyphColor: dark ? "#dcdcdc" : "#404040"
    readonly property color placeholderText: dark ? "#adadad" : "#8a8a8a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Back / Forward segmented control (20, 20, 46, 24)
    Rectangle {
        x: 20
        y: 20
        width: 46
        height: 24
        radius: 6
        color: root.btnBg

        Rectangle {
            x: 23
            y: 4
            width: 1
            height: 16
            color: root.segDivider
        }

        Canvas {
            id: navChevs
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Left chevron
                ctx.beginPath()
                ctx.moveTo(13.5, 7.5); ctx.lineTo(9.0, 12.0); ctx.lineTo(13.5, 16.5)
                ctx.stroke()
                // Right chevron
                ctx.beginPath()
                ctx.moveTo(32.5, 7.5); ctx.lineTo(37.0, 12.0); ctx.lineTo(32.5, 16.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { navChevs.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            x: 0; y: 0; width: 23; height: 24
            onClicked: root.backClicked()
        }
        MouseArea {
            x: 23; y: 0; width: 23; height: 24
            onClicked: root.forwardClicked()
        }
    }

    // List view dropdown button (74, 20, 63.5, 24)
    Rectangle {
        x: 74
        y: 20
        width: 63.5
        height: 24
        radius: 6
        color: viewMa.pressed ? root.btnPressedBg : root.btnBg

        Canvas {
            id: listIconCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.glyphColor
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                for (var i = 0; i < 3; ++i) {
                    var ly = 8.0 + i * 4.0
                    ctx.fillRect(14, ly - 0.8, 2.0, 1.6)
                    ctx.beginPath()
                    ctx.moveTo(18.5, ly); ctx.lineTo(27.0, ly)
                    ctx.stroke()
                }
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(47.0, 10.5); ctx.lineTo(50.5, 14.0); ctx.lineTo(54.0, 10.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { listIconCanvas.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: viewMa
            anchors.fill: parent
            onClicked: root.viewMenuClicked()
        }
    }

    // Grouping dropdown button (145.5, 20, 64.5, 24)
    Rectangle {
        x: 145.5
        y: 20
        width: 64.5
        height: 24
        radius: 6
        color: grpMa.pressed ? root.btnPressedBg : root.btnBg

        Canvas {
            id: grpIconCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.15
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // 2 rows of 3 tiny rounded squares
                for (var r = 0; r < 2; ++r) {
                    var ry = 7.5 + r * 6.0
                    for (var c = 0; c < 3; ++c) {
                        var rx = 14.5 + c * 4.5
                        ctx.beginPath()
                        ctx.roundedRect(rx, ry, 3.0, 3.0, 0.7, 0.7)
                        ctx.stroke()
                    }
                }
                // Thin rule between rows
                ctx.beginPath()
                ctx.moveTo(14.5, 12.0); ctx.lineTo(26.5, 12.0)
                ctx.stroke()
                // Down chevron
                ctx.lineWidth = 1.35
                ctx.beginPath()
                ctx.moveTo(48.0, 10.5); ctx.lineTo(51.5, 14.0); ctx.lineTo(55.0, 10.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { grpIconCanvas.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: grpMa
            anchors.fill: parent
            onClicked: root.groupMenuClicked()
        }
    }

    // Where: label (257.5, 24, 47.5, 16)
    Text {
        x: 257.5
        y: 24
        width: 47.5
        height: 16
        text: "Where:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.whereInk
    }

    // Location popup (311, 20, 198, 24)
    Rectangle {
        x: 311
        y: 20
        width: 198
        height: 24
        radius: 6
        color: locMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 12
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.locations[root.locationIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.controlText
        }

        Canvas {
            id: locChev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { locChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: locMa
            anchors.fill: parent
            onClicked: root.locationIndex = (root.locationIndex + 1) % root.locations.length
        }
    }

    // Expand / Collapse chevron button (517, 20, 24, 24)
    Rectangle {
        x: 517
        y: 20
        width: 24
        height: 24
        radius: 6
        color: expMa.pressed ? root.btnPressedBg : root.btnBg

        Canvas {
            id: expChev
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(7.5, 14.0); ctx.lineTo(12.0, 9.5); ctx.lineTo(16.5, 14.0)
                } else {
                    ctx.moveTo(7.5, 10.0); ctx.lineTo(12.0, 14.5); ctx.lineTo(16.5, 10.0)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { expChev.requestPaint() }
                function onExpandedChanged() { expChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: expMa
            anchors.fill: parent
            onClicked: {
                root.expanded = !root.expanded
                root.toggleExpandedClicked()
            }
        }
    }

    // Search field (590, 19.5, 190, 24.5) outer-1pt rim (exact 37..38px top, 88..89px bot)
    Canvas {
        id: searchFieldCanvas
        x: 589
        y: 18
        width: 192
        height: 28
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1.5, 190, 24.5, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 1.0, 191, 25.5, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { searchFieldCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    Canvas {
        id: searchLoupe
        x: 596
        y: 24
        width: 16
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.placeholderText
            ctx.lineWidth = 1.35
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(6.5, 6.5, 4.3, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9.8, 9.8); ctx.lineTo(13.2, 13.2)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { searchLoupe.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 613
        y: 23.5
        width: 160
        height: 16.5
        text: root.searchQuery
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.primaryText
        clip: true
        onTextEdited: root.searchQuery = text

        Text {
            anchors.fill: parent
            text: "Search"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.placeholderText
            visible: root.searchQuery.length === 0
        }
    }

    // Bottom separator (y=63.5, h=1)
    Rectangle {
        x: 0
        y: 63.5
        width: parent.width
        height: 1
        color: root.ruleColor
    }
}

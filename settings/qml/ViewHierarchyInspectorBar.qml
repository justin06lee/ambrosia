import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 270
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var views: matchNib ? ["Item 1"] : ["NSView", "NSScrollView", "NSStackView"]
    property int selectedViewIndex: 0
    property int inspectorMode: 1
    property string shortcutHint: "⌥⌘V to lock"

    signal windowMenuClicked()
    signal settingsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color segActiveBg: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color glyphColor: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Window dropdown (4, 4, 66.5, 24)
    Rectangle {
        x: 4
        y: 4
        width: 66.5
        height: 24
        radius: 6
        color: winMa.pressed ? root.btnPressedBg : root.btnBg

        Canvas {
            id: winMenuIcon
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Back overlapping window card
                ctx.beginPath()
                ctx.roundedRect(14, 7, 11, 8, 1.8, 1.8)
                ctx.stroke()
                // Front window card
                ctx.fillStyle = root.btnBg
                ctx.beginPath()
                ctx.roundedRect(17, 10, 11, 8.5, 1.8, 1.8)
                ctx.fill()
                ctx.stroke()
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(49.5, 10.5); ctx.lineTo(53.0, 14.0); ctx.lineTo(56.5, 10.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { winMenuIcon.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: winMa
            anchors.fill: parent
            onClicked: root.windowMenuClicked()
        }
    }

    // Current View: label (72.5, 8, 86.5, 16)
    Text {
        x: 72.5
        y: 8
        width: 86.5
        height: 16
        text: "Current View:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // View picker button (161, 4, 77, 24)
    Rectangle {
        x: 161
        y: 4
        width: 77
        height: 24
        radius: 6
        color: viewBtnMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 11
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.views[root.selectedViewIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: viewChev
            x: parent.width - 24
            y: 6
            width: 14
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
                ctx.moveTo(2.5, 4.0); ctx.lineTo(6.5, 8.2); ctx.lineTo(10.5, 4.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { viewChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: viewBtnMa
            anchors.fill: parent
            onClicked: root.selectedViewIndex = (root.selectedViewIndex + 1) % root.views.length
        }
    }

    // Shortcut hint (240, 9, 71, 14)
    Text {
        x: 240
        y: 9
        width: 84
        height: 14
        text: root.shortcutHint
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    // Mode segmented control (412, 4, 64, 24)
    Rectangle {
        x: 412
        y: 4
        width: 64
        height: 24
        radius: 6
        color: root.btnBg

        Rectangle {
            x: root.inspectorMode === 0 ? 0 : 32
            y: 0
            width: 32
            height: 24
            radius: 6
            color: root.segActiveBg
        }

        Canvas {
            id: segIcons
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.glyphColor
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                // Left segment: 3 horizontal slider bars
                var ys = [8.5, 12.0, 15.5]
                var knobs = [13.5, 19.0, 15.5]
                for (var i = 0; i < 3; ++i) {
                    ctx.beginPath()
                    ctx.moveTo(10.0, ys[i]); ctx.lineTo(22.0, ys[i])
                    ctx.stroke()
                    ctx.fillStyle = root.inspectorMode === 0 ? root.segActiveBg : root.btnBg
                    ctx.beginPath()
                    ctx.arc(knobs[i], ys[i], 1.7, 0, Math.PI * 2)
                    ctx.fill()
                    ctx.stroke()
                }
                // Right segment: bounds / crop frame icon
                ctx.beginPath()
                ctx.roundedRect(43.5, 8.0, 9.0, 8.0, 1.2, 1.2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(41.5, 9.5); ctx.lineTo(43.5, 9.5)
                ctx.moveTo(44.8, 6.0); ctx.lineTo(44.8, 8.0)
                ctx.moveTo(52.5, 14.5); ctx.lineTo(54.5, 14.5)
                ctx.moveTo(51.2, 16.0); ctx.lineTo(51.2, 18.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { segIcons.requestPaint() }
                function onInspectorModeChanged() { segIcons.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            x: 0; y: 0; width: 32; height: 24
            onClicked: root.inspectorMode = 0
        }
        MouseArea {
            x: 32; y: 0; width: 32; height: 24
            onClicked: root.inspectorMode = 1
        }
    }

    // Bottom-right gear button (461, 251, 16x16)
    Canvas {
        id: gearIcon
        x: 461
        y: 251
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.glyphColor
            var cx = 8, cy = 8
            for (var i = 0; i < 8; ++i) {
                var a = i * Math.PI / 4
                ctx.save()
                ctx.translate(cx, cy)
                ctx.rotate(a)
                ctx.beginPath()
                ctx.roundedRect(-1.3, -6.5, 2.6, 13.0, 0.8, 0.8)
                ctx.fill()
                ctx.restore()
            }
            ctx.beginPath()
            ctx.arc(cx, cy, 4.6, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = root.bgColor
            ctx.beginPath()
            ctx.arc(cx, cy, 2.2, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { gearIcon.requestPaint() }
        }
        Component.onCompleted: requestPaint()

        MouseArea {
            anchors.fill: parent
            onClicked: root.settingsClicked()
        }
    }
}

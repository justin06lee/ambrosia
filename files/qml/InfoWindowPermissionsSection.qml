import QtQuick
import Ambrosia

// Finder Get Info Sharing & Permissions Section (Finder.app/InfoWindowPermissionsView.nib, 262x214).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 262
    implicitHeight: 214
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property string summaryText: "You can only read"
    property bool ignoreOwnership: true

    signal addClicked()
    signal removeClicked()
    signal actionsClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color chevronColor: dk ? "#909090" : "#757575"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color hdrTopRim: dk ? "#222222" : "#fbfbfb"
    readonly property color hdrBg: dk ? "#1e1e1e" : "#ffffff"
    readonly property color hdrDiv: dk ? "#424242" : "#e5e5e5"
    readonly property color hdrBotLine: dk ? "#383838" : "#e5e5e5"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color segDiv: dk ? "#646363" : "#b4b4b4"
    readonly property color cbOff: dk ? "#393838" : "#e6e6e6"
    readonly property color cbOn: dk ? "#434141" : "#dbdbdb"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        x: 7
        y: 3
        width: 13
        height: 13
        property color ink: root.chevronColor
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.6, 3.0)
            ctx.lineTo(8.4, 6.5)
            ctx.lineTo(4.6, 10.0)
            ctx.stroke()
        }
    }

    Text {
        x: 22
        y: 2.5
        height: 14
        text: "Sharing & Permissions:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 14
        y: 24
        width: 234
        height: 14
        text: root.summaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Name | Privilege permissions table (14, 46, 233x113)
    Rectangle {
        x: 14
        y: 46
        width: 233
        height: 113
        color: root.wellBorder

        // Header top & left 1pt edge
        Rectangle {
            x: 0
            y: 0
            width: 232
            height: 1
            color: root.hdrTopRim
        }
        Rectangle {
            x: 0
            y: 0
            width: 1
            height: 29
            color: root.hdrTopRim
        }

        // Table header row (y=1..28 -> root y=47..74)
        Rectangle {
            x: 1
            y: 1
            width: 231
            height: 27
            color: root.hdrBg

            Text {
                x: 10
                y: 0
                height: 27
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                color: root.dk ? "#e3e3e3" : "#343434"
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 115.5
                y: 6
                width: 1
                height: 15
                color: root.hdrDiv
            }

            Text {
                x: 121
                y: 0
                height: 27
                text: "Privilege"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                color: root.dk ? "#e3e3e3" : "#343434"
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Rectangle {
                x: 230
                y: 6
                width: 1
                height: 15
                color: root.hdrDiv
            }
        }

        // Header bottom hairline (y=28 -> root y=74)
        Rectangle {
            x: 1
            y: 28
            width: 231
            height: root.dk ? 1 : 1.5
            color: root.hdrBotLine
        }

        // Table body (y=29..112 -> root y=75..158)
        Rectangle {
            x: 1
            y: root.dk ? 29 : 29.5
            width: 231
            height: root.dk ? 83 : 82.5
            color: (root.dk && !root.matchNib) ? "#1e1e1e" : "#ffffff"
            clip: true

            Repeater {
                model: root.dk ? 0 : 6
                Rectangle {
                    x: 0
                    y: index * 16 - 0.5
                    width: parent.width
                    height: 16
                    color: (index % 2 === 0) ? "#ffffff" : "#f4f5f5"
                }
            }

            Rectangle {
                visible: !root.dk
                x: 115
                y: 0
                width: 1
                height: parent.height
                color: Qt.rgba(0, 0, 0, 0.10)
            }
        }
    }

    // 3-segment action bar: + | − | (…) (15, 163, 67x20)
    Rectangle {
        x: 15
        y: 163
        width: 67
        height: 20
        radius: 5
        color: root.ctrlFill

        Rectangle { x: 22; y: 4; width: 1; height: 12; color: root.segDiv }
        Rectangle { x: 44; y: 4; width: 1; height: 12; color: root.segDiv }

        Canvas {
            property color ink: root.textControl
            onInkChanged: requestPaint()
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                // +
                ctx.beginPath()
                ctx.moveTo(7.5, 10); ctx.lineTo(14.5, 10)
                ctx.moveTo(11, 6.5); ctx.lineTo(11, 13.5)
                ctx.stroke()
                // -
                ctx.beginPath()
                ctx.moveTo(29.5, 10); ctx.lineTo(36.5, 10)
                ctx.stroke()
                // (...) circle
                ctx.beginPath()
                ctx.arc(55.5, 10, 5.2, 0, Math.PI * 2)
                ctx.stroke()
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(55.5 + i * 2.5, 10, 0.75, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }
    }

    // Checked Ignore ownership checkbox (15, 191)
    Item {
        x: 15
        y: 191
        width: 195
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 3.5
            color: root.ignoreOwnership ? (root.matchNib ? root.cbOn : "#017aff") : root.cbOff

            Canvas {
                visible: root.ignoreOwnership
                property color ink: root.matchNib ? root.textControl : "#ffffff"
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            text: "Ignore ownership on this volume"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.dk ? "#e3e3e3" : "#343434"
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ignoreOwnership = !root.ignoreOwnership
        }
    }

    Rectangle {
        x: 0
        y: 212.5
        width: 262
        height: 1
        color: root.ruleColor
    }
}

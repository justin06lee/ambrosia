// macOS 27.3 Golden Gate Automator Action Results view (Automator.framework).
// Pixel-matched against macOS 27.3 AMResultsView.nib (500×180 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 180
    width: implicitWidth
    height: implicitHeight

    property int viewMode: 0 // 0=icons, 1=list, 2=text
    property real iconScale: 0.0
    property string searchQuery: ""

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color segTrack: dark ? "#353333" : "#ebebeb"
    readonly property color segSel: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color glyphColor: dark ? "#0a0a0a" : "#141414"
    readonly property color trackColor: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#777777"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"

    onDarkChanged: {
        segGlyphs.requestPaint()
        smallPerson.requestPaint()
        largePerson.requestPaint()
        searchGlyph.requestPaint()
    }
    onViewModeChanged: segGlyphs.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 3-segment view switcher (x:10 y:10 w:75 h:20)
    Rectangle {
        x: 10
        y: 10
        width: 75
        height: 20
        radius: 5
        color: root.segTrack

        Rectangle {
            x: root.viewMode * 25
            y: 0
            width: 25
            height: 20
            radius: 5
            color: root.segSel
        }

        // Divider between unselected segments
        Rectangle {
            x: root.viewMode === 0 ? 50 : 25
            y: 4
            width: 1
            height: 12
            visible: root.viewMode !== 1
            color: root.segDiv
        }

        Canvas {
            id: segGlyphs
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var fg = root.glyphColor.toString()
                ctx.strokeStyle = fg
                ctx.fillStyle = fg
                ctx.lineWidth = 1.1

                // Segment 0: 2x2 grid icon
                ctx.strokeRect(7.5, 5.5, 3.5, 3.5)
                ctx.strokeRect(13.5, 5.5, 3.5, 3.5)
                ctx.strokeRect(7.5, 11.5, 3.5, 3.5)
                ctx.strokeRect(13.5, 11.5, 3.5, 3.5)

                // Segment 1: 4 list lines
                ctx.beginPath()
                for (var i = 0; i < 4; i++) {
                    var ly = 5.8 + i * 2.8
                    ctx.moveTo(31.5, ly)
                    ctx.lineTo(43.5, ly)
                }
                ctx.stroke()

                // Segment 2: {} braces
                ctx.font = "11px sans-serif"
                ctx.textAlign = "center"
                ctx.textBaseline = "middle"
                ctx.fillText("{ }", 62.5, 10.2)
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(m) {
                root.viewMode = Math.max(0, Math.min(2, Math.floor(m.x / 25)))
            }
        }
    }

    // Small icon-size preview badge (x:93 y:17 w:9 h:7.5)
    Canvas {
        id: smallPerson
        x: 93
        y: 17
        width: 9
        height: 8
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#8b8b8b" : "#3a3a3a"
            ctx.lineWidth = 0.8
            ctx.strokeRect(0.5, 0.5, 8.0, 6.5)
            ctx.fillStyle = root.dark ? "#464646" : "#2e2e2e"
            ctx.beginPath()
            ctx.arc(4.5, 3.0, 1.4, 0, Math.PI * 2)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(4.5, 7.2, 2.7, Math.PI, 0)
            ctx.fill()
        }
    }

    // Icon-size slider (track x:112..200 y:18.5 h:4, white pill knob)
    Rectangle {
        x: 112
        y: 18.5
        width: 88
        height: 4
        radius: 2
        color: root.trackColor
    }

    Rectangle {
        x: 110 + root.iconScale * 68
        y: 13
        width: 19
        height: 14
        radius: 7
        color: "#ffffff"
        border.width: root.dark ? 0 : 0.5
        border.color: "#d4d4d4"
    }

    MouseArea {
        x: 110
        y: 10
        width: 90
        height: 20
        onPressed: function(m) { root.iconScale = Math.max(0, Math.min(1, m.x / width)) }
        onPositionChanged: function(m) { if (pressed) root.iconScale = Math.max(0, Math.min(1, m.x / width)) }
    }

    // Large icon-size preview badge (x:208 y:14 w:16 h:12.5)
    Canvas {
        id: largePerson
        x: 208
        y: 14
        width: 16
        height: 13
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dark ? "#8b8b8b" : "#3a3a3a"
            ctx.lineWidth = 0.9
            ctx.strokeRect(0.5, 0.5, 15.0, 11.5)
            ctx.fillStyle = root.dark ? "#464646" : "#2e2e2e"
            ctx.beginPath()
            ctx.arc(8.0, 4.6, 2.4, 0, Math.PI * 2)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(8.0, 12.2, 4.8, Math.PI, 0)
            ctx.fill()
        }
    }

    // Search field (x:321 y:9 w:170 h:22 r:11)
    Rectangle {
        x: 321
        y: 9
        width: 170
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchGlyph
            x: 6
            y: 4
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderColor.toString()
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.5, 5.8, 3.6, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.2, 8.5)
                ctx.lineTo(11.2, 11.5)
                ctx.stroke()
            }
        }

        Text {
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            visible: root.searchQuery.length === 0
            text: "Name"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Results well (x:10 y:38 w:480 h:132)
    Rectangle {
        x: 10
        y: 38
        width: 480
        height: 132
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }
}

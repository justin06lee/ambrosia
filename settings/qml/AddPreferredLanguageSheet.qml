// macOS 27.3 Golden Gate System Settings Add Preferred Language sheet (IntlPreferences).
// Pixel-matched against macOS 27.3 IPAddLanguageSheet-win-515x408 (515×408 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 515
    implicitHeight: 408
    width: implicitWidth
    height: implicitHeight

    property string searchQuery: ""
    property bool showUnsupportedNotice: true

    signal helpRequested()
    signal cancelled()
    signal addRequested()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color placeholderColor: dark ? "#adadad" : "#898989"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    onDarkChanged: {
        searchGlyph.requestPaint()
        warnGlyph.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 24.5
        text: "Select a preferred language to add"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Search field (x:334 y:19 w:162 h:26 r:13)
    Rectangle {
        x: 334
        y: 19
        width: 162
        height: 26
        radius: 13
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchGlyph
            x: 8
            y: 6
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.placeholderColor.toString()
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(5.5, 5.5, 3.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(8.4, 8.4)
                ctx.lineTo(11.6, 11.6)
                ctx.stroke()
            }
        }

        Text {
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            visible: root.searchQuery.length === 0
            text: "Search"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 10
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchQuery
            onTextEdited: root.searchQuery = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            clip: true
        }
    }

    // Language list well (x:20 y:52 w:475 h:268)
    Rectangle {
        x: 20
        y: 52
        width: 475
        height: 268
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Caution triangle badge (x:20 y:329 w:16 h:15)
    Canvas {
        id: warnGlyph
        x: 20
        y: 329
        width: 16
        height: 15
        visible: root.showUnsupportedNotice
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.moveTo(8.0, 1.2)
            ctx.lineTo(14.8, 13.6)
            ctx.lineTo(1.2, 13.6)
            ctx.closePath()
            ctx.fillStyle = "#f5c211"
            ctx.fill()
            ctx.strokeStyle = root.dark ? "#e8e8e8" : "#d6d6d6"
            ctx.lineWidth = 1.1
            ctx.lineJoin = "round"
            ctx.stroke()

            ctx.fillStyle = "#ffffff"
            ctx.fillRect(7.3, 5.0, 1.4, 4.4)
            ctx.beginPath()
            ctx.arc(8.0, 11.2, 0.85, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 44
        y: 329
        visible: root.showUnsupportedNotice
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "While some applications and web pages can use the selected language, it is not fully\nsupported by macOS."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // Circular Help button (x:20 y:364 w:24 h:24)
    Rectangle {
        x: 20
        y: 364
        width: 24
        height: 24
        radius: 12
        color: helpArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.variableAxes: ({ opsz: 14 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpArea
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Cancel button (x:343 y:364 w:70 h:24)
    Rectangle {
        x: 343
        y: 364
        width: 70
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add button (x:425 y:364 w:70 h:24)
    Rectangle {
        x: 425
        y: 364
        width: 70
        height: 24
        radius: 6
        color: addArea.pressed ? (root.dark ? "#464545" : "#dfdfdf") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            color: root.buttonInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: addArea
            anchors.fill: parent
            onClicked: root.addRequested()
        }
    }
}

import QtQuick
import Qt.labs.platform as Platform
import Ambrosia

// Shared macOS Password Assistant panel, pixel-matched to macOS 27.3
// SecurityInterface.framework SFPasswordAsstView.nib (348×227 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 348
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string passwordType: "Manual"
    property string suggestion: ""
    onSuggestionChanged: if (sugInput.text !== suggestion) sugInput.text = suggestion
    property int passwordLength: 12
    property int minLength: 8
    property int maxLength: 31
    property real quality: 1.0
    property var tips: [
        "Small System Font Text",
        "Small System Font Text",
        "Small System Font Text"
    ]

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tipsInk: dark ? "#e9e9e9" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: (Theme.increaseContrast || Theme.showBorders) ? (dark ? "#8e8c8a" : "#707070") : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"
    readonly property color comboBtnFill: dark ? "#343434" : "#ededed"
    readonly property color trackFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackActive: activeControls
        ? Theme.accent.bg
        : (dark ? "#616060" : "#d0d0d0")
    readonly property color tickColor: dark ? "#666565" : "#c8c8c8"
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"
    readonly property color tipsBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color tipsFill: dark ? "#636363" : "#ffffff"

    Text { x: 10; y: 15; width: 64; height: 14; text: "Type:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 80.5; y: 12; width: 255.5; height: 20; radius: 6
        color: root.ctrlFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: 20
            text: root.passwordType
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 6.5
            y: 4; width: 10; height: 13
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.7, 5.0); ctx.lineTo(5.0, 2.7); ctx.lineTo(7.3, 5.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.7, 8.0); ctx.lineTo(5.0, 10.3); ctx.lineTo(7.3, 8.0)
                ctx.stroke()
            }
        }
    }

    Text { x: 10; y: 43; width: 64; height: 14; text: "Suggestion:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 79.5; y: 39; width: 257.5; height: 22; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        Rectangle { visible: sugInput.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: 9; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
        TextInput {
            id: sugInput
            x: 7; y: 0; width: parent.width - 30; height: 22
            text: root.suggestion
            onTextChanged: root.suggestion = text
            Accessible.role: Accessible.EditableText
            Accessible.name: "Password Suggestion"
            color: root.ctrlInk
            selectionColor: Theme.textHighlight
            selectedTextColor: root.ctrlInk
            selectByMouse: true
            clip: true
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onPressed: (mouse) => { mouse.accepted = true; sugInput.forceActiveFocus(); sugCtxMenu.open(); }
            }
            Platform.Menu {
                id: sugCtxMenu
                Platform.MenuItem { text: "Cut"; enabled: sugInput.selectedText.length > 0; onTriggered: sugInput.cut() }
                Platform.MenuItem { text: "Copy"; enabled: sugInput.selectedText.length > 0; onTriggered: sugInput.copy() }
                Platform.MenuItem { text: "Paste"; enabled: sugInput.canPaste; onTriggered: sugInput.paste() }
                Platform.MenuSeparator {}
                Platform.MenuItem { text: "Select All"; enabled: sugInput.text.length > 0; onTriggered: sugInput.selectAll() }
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 4
            y: 4; width: 19; height: 14; radius: 3.5
            color: root.comboBtnFill
            Canvas {
                anchors.centerIn: parent
                width: 9; height: 9
                property color ink: root.ctrlInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(1.8, 3.2); ctx.lineTo(4.5, 5.9); ctx.lineTo(7.2, 3.2)
                    ctx.stroke()
                }
            }
        }
    }

    Text { x: 10; y: 74; width: 64; height: 14; text: "Length:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Item {
        id: slider
        x: 80.5; y: 72; width: 233.5; height: 18
        readonly property real frac: (root.passwordLength - root.minLength) / Math.max(1, root.maxLength - root.minLength)
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: "Password Length"
        Accessible.description: String(root.passwordLength) + " characters"
        Keys.onLeftPressed: event => { root.passwordLength = Math.max(root.minLength, root.passwordLength - 1); event.accepted = true; }
        Keys.onRightPressed: event => { root.passwordLength = Math.min(root.maxLength, root.passwordLength + 1); event.accepted = true; }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Home) { root.passwordLength = root.minLength; event.accepted = true; }
            else if (event.key === Qt.Key_End) { root.passwordLength = root.maxLength; event.accepted = true; }
        }

        Rectangle {
            visible: slider.activeFocus
            x: slider.frac * (slider.width - 10) - 3; y: -3; width: 16; height: 24; radius: 8
            color: "transparent"
            border.width: 2.5
            border.color: root.focusRing
        }

        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.trackFill
            Rectangle {
                x: 0; y: 0; width: Math.max(4, Math.min(parent.width, slider.frac * (slider.width - 10) + 5)); height: 4; radius: 2
                color: root.trackActive
            }
        }

        Repeater {
            model: 24
            Rectangle {
                x: 4 + index * ((slider.width - 10) / 23)
                y: 14
                width: 2; height: 2; radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: slider.frac * (slider.width - 10)
            y: 0; width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 5) / (slider.width - 10)))
                root.passwordLength = Math.round(root.minLength + f * (root.maxLength - root.minLength))
            }
            onPressed: function(m) { updateFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) updateFromX(m.x) }
            onWheel: function(w) {
                const delta = (w.angleDelta.y !== 0 ? w.angleDelta.y : w.angleDelta.x) > 0 ? 1 : -1;
                root.passwordLength = Math.max(root.minLength, Math.min(root.maxLength, root.passwordLength + delta));
                w.accepted = true;
            }
        }
    }

    Text {
        x: 320; y: 74.5; width: 16; height: 13
        text: String(root.passwordLength)
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: 400
        font.variableAxes: ({ "opsz": 10 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text { x: 10; y: 102; width: 64; height: 14; text: "Quality:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    // macOS 27.3 glossy red->orange->yellow->green password strength meter (hidden when empty)
    Rectangle {
        visible: root.quality > 0 && root.suggestion.length > 0
        x: 81; y: 98.5; width: 254; height: 21; radius: 5
        color: root.dark ? "#1e1e1e" : "#eeeeee"
        border.width: 1
        border.color: "#1a1919"
        clip: true
        Accessible.role: Accessible.ProgressBar
        Accessible.name: "Password Quality"
        Accessible.description: Math.round(Math.max(0, Math.min(1, root.quality)) * 100) + "%"

        Canvas {
            anchors.fill: parent
            anchors.margins: 1
            property real q: Math.max(0, Math.min(1, root.quality))
            onQChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var fw = width * q
                if (fw <= 0) return
                // Full-height base red->orange->yellow->green spectrum
                var bot = ctx.createLinearGradient(0, 0, width, 0)
                bot.addColorStop(0.0, "#e52f13")
                bot.addColorStop(0.25, "#ff6c41")
                bot.addColorStop(0.50, "#ffc94e")
                bot.addColorStop(0.72, "#dafc49")
                bot.addColorStop(0.86, "#13fa38")
                bot.addColorStop(1.0, "#02f732")
                ctx.fillStyle = bot
                ctx.fillRect(0, 0, fw, height)
                // Glossy top-half highlight band
                var top = ctx.createLinearGradient(0, 0, width, 0)
                top.addColorStop(0.0, "#ec887f")
                top.addColorStop(0.25, "#fea08e")
                top.addColorStop(0.50, "#ffce9a")
                top.addColorStop(0.72, "#fffba2")
                top.addColorStop(0.86, "#c3fd99")
                top.addColorStop(1.0, "#89fc95")
                ctx.fillStyle = top
                ctx.fillRect(0, 0, fw, height * 0.5)
                // Top inner specular rim
                ctx.fillStyle = "rgba(85, 85, 85, 0.55)"
                ctx.fillRect(0, 0, width, 1)
            }
        }
    }

    Rectangle { x: 0; y: 127.5; width: 348; height: 1; color: root.dividerColor }

    Text { x: 8; y: 136.5; width: 26; height: 13; text: "Tips:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: 400; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 10; y: 155; width: 326; height: 60
        color: root.tipsFill
        border.width: 1
        border.color: root.tipsBorder
        clip: true

        Column {
            x: 3; y: 0.5; width: parent.width - 6; spacing: 7
            Repeater {
                model: root.tips
                Text {
                    width: parent.width; height: 15
                    text: modelData
                    color: root.tipsInk
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.variableAxes: ({ "opsz": 11 })
                    renderType: Text.NativeRendering
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }
    }
}

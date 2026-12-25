// macOS 27.3 VoiceOver Utility Braille Layout tab pane (Braille-LayoutTab.nib, 562×384).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 562
    implicitHeight: 384

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool showMultipleItems: true
    property bool useDots7And8: true
    property bool useWordWrap: true
    property bool turnPagesWhenPanning: true
    property bool displayTextStyle: true
    property bool showAlertDuration: true
    property real alertDuration: 0.400
    property real chordDuration: 1.000
    property string autoAdvanceText: ""
    signal textFieldLabelsClicked()
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: true
        signal toggled()
        x: 125.5; width: 320; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    CheckControl { y: 18; label: "Show multiple items"; checked: root.showMultipleItems; onToggled: { root.showMultipleItems = !root.showMultipleItems; root.settingsEdited() } }
    CheckControl { y: 40; label: "Use dots 7 and 8 to indicate VoiceOver cursor"; checked: root.useDots7And8; onToggled: { root.useDots7And8 = !root.useDots7And8; root.settingsEdited() } }
    CheckControl { y: 62; label: "Use word wrap"; checked: root.useWordWrap; onToggled: { root.useWordWrap = !root.useWordWrap; root.settingsEdited() } }
    CheckControl { y: 84; label: "Turn pages when panning"; checked: root.turnPagesWhenPanning; onToggled: { root.turnPagesWhenPanning = !root.turnPagesWhenPanning; root.settingsEdited() } }
    CheckControl { y: 106; label: "Display text style"; checked: root.displayTextStyle; onToggled: { root.displayTextStyle = !root.displayTextStyle; root.settingsEdited() } }
    CheckControl { y: 130; label: "Show alert messages for duration:"; checked: root.showAlertDuration; onToggled: { root.showAlertDuration = !root.showAlertDuration; root.settingsEdited() } }

    // Alert duration slider (6 ticks)
    Item {
        id: alertSlider
        x: 173; y: 161; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#363636" : "#e2e2e2"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.alertDuration + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 6
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 5.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.alertDuration
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.alertDuration = Math.max(0, Math.min(1, (mx - 10) / (alertSlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 166; y: 180.5
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 350; y: 180.5; width: 43.5
        horizontalAlignment: Text.AlignRight
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Ignore Chord Duration
    Text {
        x: 126; y: 210
        text: "Ignore Chord Duration:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        id: chordSlider
        x: 173; y: 241; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#363636" : "#e2e2e2"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.chordDuration + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 11
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 10.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.chordDuration
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.chordDuration = Math.max(0, Math.min(1, (mx - 10) / (chordSlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 154.5; y: 260.5
        text: "0 seconds"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 344; y: 260.5; width: 60
        horizontalAlignment: Text.AlignRight
        text: "1 second"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Auto Advance Duration + input + stepper + seconds
    Text {
        x: 125.5; y: 290.5
        text: "Auto Advance Duration:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 275.5; y: 285; width: 62; height: 26; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.autoAdvanceText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
            onTextEdited: {
                root.autoAdvanceText = text
                root.settingsEdited()
            }
        }
    }

    Rectangle {
        x: 339.5; y: 286; width: 20; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Rectangle {
            x: 3.5; y: 11.5; width: 13; height: 1
            color: root.dark ? "#5a5959" : "#cfcfcf"
        }

        Canvas {
            id: stepArrows
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.5, 8.2); ctx.lineTo(10.0, 4.7); ctx.lineTo(13.5, 8.2)
                ctx.moveTo(6.5, 15.8); ctx.lineTo(10.0, 19.3); ctx.lineTo(13.5, 15.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(e) {
                var v = parseInt(root.autoAdvanceText || "0", 10)
                if (isNaN(v)) v = 0
                v = e.y < height / 2 ? v + 1 : Math.max(0, v - 1)
                root.autoAdvanceText = String(v)
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 363; y: 290.5
        text: "seconds"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Text Field Labels...
    Rectangle {
        x: 125.5; y: 326; width: 135.5; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Text Field Labels..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.textFieldLabelsClicked()
        }
    }
}

import QtQuick
import Ambrosia

// macOS 27.3 DictationServices.framework CommandPreferencesView.nib (433x370):
// Voice Control preferences pane with Enable checkbox, Language/Microphone/Overlay popups, options, and Commands/Vocabulary actions.
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 370

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool voiceControlEnabled: true
    property string languageText: matchNib ? "<<Do Not Localize>>" : "English (United States)"
    property string microphoneText: matchNib ? "<<Do Not Localize>>" : "Automatic"
    property string overlayText: matchNib ? "<<Do Not Localize>>" : "None"
    property string statusText: matchNib ? "<<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>>" : "Voice Control is ready."
    property bool showHints: true
    property bool playSound: true

    signal actionMenuClicked()
    signal commandsClicked()
    signal vocabularyClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 393
        text: "Voice Control allows you to edit text and interact with your computer by speaking to it."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Enable Voice Control checkbox (x=20, y=64)
    Item {
        x: 20
        y: 64
        width: 220
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.voiceControlEnabled ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.voiceControlEnabled
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Enable Voice Control"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.voiceControlEnabled = !root.voiceControlEnabled
        }
    }

    // Language row
    Text {
        x: 38
        y: 124
        width: 78
        horizontalAlignment: Text.AlignRight
        text: "Language:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 124
        y: 120
        width: 220
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.languageText
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    // Microphone row (pull-down chevron)
    Text {
        x: 38
        y: 158
        width: 78
        horizontalAlignment: Text.AlignRight
        text: "Microphone:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 124
        y: 154
        width: 220
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.microphoneText
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.8); ctx.lineTo(7.0, 8.8); ctx.lineTo(10.0, 5.8)
                ctx.stroke()
            }
        }
    }

    // Overlay row
    Text {
        x: 38
        y: 192
        width: 78
        horizontalAlignment: Text.AlignRight
        text: "Overlay:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 124
        y: 188
        width: 220
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.overlayText
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2); ctx.lineTo(7.0, 2.2); ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8); ctx.lineTo(7.0, 11.8); ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    // Status line
    Text {
        x: 44
        y: 237
        width: 369
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    // Show hints checkbox (x=20, y=268)
    Item {
        x: 20
        y: 268
        width: 160
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.showHints ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.showHints
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Show hints"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.showHints = !root.showHints
        }
    }

    // Play sound checkbox (x=20, y=290)
    Item {
        x: 20
        y: 290
        width: 320
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.playSound ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.playSound
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Play sound when command is recognized"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.playSound = !root.playSound
        }
    }

    // Action menu pull-down button (...) v (x=20, y=326, w=62.5, h=24)
    Rectangle {
        x: 20
        y: 326
        width: 62.5
        height: 24
        radius: 6
        color: root.btnBg

        Canvas {
            anchors.fill: parent
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.25
                // Circle with 3 dots
                ctx.beginPath()
                ctx.arc(19.5, 12.0, 6.0, 0, Math.PI * 2)
                ctx.stroke()
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(19.5 + i * 2.8, 12.0, 0.9, 0, Math.PI * 2)
                    ctx.fill()
                }
                // Down chevron
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(46.0, 10.6)
                ctx.lineTo(49.0, 13.6)
                ctx.lineTo(52.0, 10.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.actionMenuClicked()
        }
    }

    // Commands… button
    Rectangle {
        x: 195
        y: 326
        width: 103
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Commands\u2026"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.commandsClicked()
        }
    }

    // Vocabulary… button
    Rectangle {
        x: 310
        y: 326
        width: 103
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Vocabulary\u2026"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.vocabularyClicked()
        }
    }
}

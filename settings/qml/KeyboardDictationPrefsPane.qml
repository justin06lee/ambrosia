import QtQuick
import Ambrosia

// macOS 27.3 DictationServices.framework DictationPreferencesView.nib (622x332):
// Keyboard Dictation settings pane with On/Off radios, Language/Shortcut popups, conflict warnings, and Privacy action.
Item {
    id: root
    implicitWidth: 622
    implicitHeight: 332

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool dictationOn: true
    property string introText: matchNib
        ? "<<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>>"
        : "Dictation lets you speak text wherever you can type it on your computer."
    property string micSelectText: matchNib ? "<<Do Not Localize..." : "Automatic"
    property string micWarningText: matchNib
        ? "<<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>>"
        : "Select a microphone to use for dictation."
    property string languageText: matchNib ? "<<Do not localize>>" : "English (United States)"
    property string shortcutText: matchNib ? "<<Do not localize>>" : "Press Control Key Twice"
    property string footerInfoText: matchNib
        ? "<<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>> <<Do Not Localize>>"
        : "Audio from dictation is processed on-device when supported for the selected language."

    signal aboutPrivacyClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color textSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color radioOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioDot: dark ? "#e3e2e2" : "#212121"
    readonly property color warnYellow: dark ? "#ffd601" : "#ffcc03"
    readonly property color sqBg: dark ? "#403f3f" : "#f1f1f1"
    readonly property color sqBorder: dark ? "#5b5959" : "#afafaf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left column: mic selector label + warning triangle + text
    Text {
        x: 37
        y: 105
        width: 145
        text: root.micSelectText
        color: root.textSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    // Original Ambrosia 16x16 yellow warning triangle (top-left)
    Canvas {
        x: 20
        y: 127
        width: 16
        height: 16
        property color fillCol: root.warnYellow
        onFillColChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.moveTo(8.0, 1.8)
            ctx.lineTo(14.8, 13.8)
            ctx.lineTo(1.2, 13.8)
            ctx.closePath()
            ctx.fillStyle = fillCol
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = "#ffffff"
            ctx.lineJoin = "round"
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.fillRect(7.35, 5.4, 1.3, 4.6)
            ctx.beginPath()
            ctx.arc(8.0, 11.7, 0.85, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 43
        y: 129
        width: 158
        text: root.micWarningText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Top-right intro paragraph
    Text {
        x: 198
        y: 18
        width: 382
        text: root.introText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Dictation: (•) On  ( ) Off
    Text {
        x: 236
        y: 69
        width: 65.5
        horizontalAlignment: Text.AlignRight
        text: "Dictation:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Item {
        x: 307.5
        y: 71
        width: 44
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.dictationOn ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.dictationOn
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22
            y: 0
            text: "On"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.dictationOn = true
        }
    }

    Item {
        x: 353
        y: 71
        width: 46
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: !root.dictationOn ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: !root.dictationOn
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: root.radioDot
            }
        }
        Text {
            x: 22
            y: 0
            text: "Off"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.dictationOn = false
        }
    }

    // Language row
    Text {
        x: 236
        y: 99
        width: 65.5
        horizontalAlignment: Text.AlignRight
        text: "Language:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 306.5
        y: 95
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

    // Shortcut row
    Text {
        x: 236
        y: 134
        width: 65.5
        horizontalAlignment: Text.AlignRight
        text: "Shortcut:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 306.5
        y: 130
        width: 220
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.shortcutText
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

    // Shortcut conflict badge + label (x=306.5, y=162)
    Rectangle {
        x: 306.5
        y: 162
        width: 16
        height: 16
        color: root.sqBg
        border.width: 1
        border.color: root.sqBorder
    }

    Text {
        x: 327.5
        y: 163
        width: 190
        text: "Shortcut used by another action"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Footer explanatory paragraph
    Text {
        x: 198
        y: 186
        width: 402
        text: root.footerInfoText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    // Bottom-left warning triangle + Voice Control conflict message
    Canvas {
        x: 20
        y: 292
        width: 16
        height: 16
        property color fillCol: root.warnYellow
        onFillColChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.moveTo(8.0, 1.8)
            ctx.lineTo(14.8, 13.8)
            ctx.lineTo(1.2, 13.8)
            ctx.closePath()
            ctx.fillStyle = fillCol
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = "#ffffff"
            ctx.lineJoin = "round"
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.fillRect(7.35, 5.4, 1.3, 4.6)
            ctx.beginPath()
            ctx.arc(8.0, 11.7, 0.85, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 44
        y: 294
        width: 356
        text: "Keyboard Dictation is disabled while Voice Control is turned on."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // About Dictation & Privacy… button
    Rectangle {
        x: 413.5
        y: 288
        width: 188.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "About Dictation & Privacy\u2026"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.aboutPrivacyClicked()
        }
    }
}

import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string orientation: "Horizontal"
    property var orientationChoices: ["Horizontal", "Vertical"]
    property string fontSize: "36"
    property var fontSizeChoices: ["14", "16", "18", "24", "36"]
    property bool showPredictiveCompletions: true
    property bool useWubiHua: true
    property bool adjustWordFrequency: false
    property bool mapNumpadToLetters: false
    property bool useHalfwidthPunctuation: true

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    width: 400
    height: 427
    implicitWidth: 400
    implicitHeight: 427

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Section heading: Candidate window: (51, 20, 119.5x16)
    Text {
        x: 53
        y: 20
        text: "Candidate window:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
    }

    // Orientation row: label (63, 48) + popup (144.5, 44, 109.5x24)
    Text {
        x: 65
        y: 48
        text: "Orientation:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
    }

    Rectangle {
        x: 144.5
        y: 44
        width: 109.5
        height: 24
        radius: 6
        color: orientMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.orientation
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        Canvas {
            x: parent.width - 19
            y: 4
            width: 14
            height: 16
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.2); ctx.lineTo(10.0, 6.2)
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.8); ctx.lineTo(10.0, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: orientMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.orientationChoices.indexOf(root.orientation)
                root.orientation = root.orientationChoices[(idx + 1) % root.orientationChoices.length]
            }
        }
    }

    // Font size row: label (63, 82) + popup (144.5, 78, 109.5x24)
    Text {
        x: 65
        y: 82
        text: "Font size:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
    }

    Rectangle {
        x: 144.5
        y: 78
        width: 109.5
        height: 24
        radius: 6
        color: sizeMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.fontSize
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        Canvas {
            x: parent.width - 19
            y: 4
            width: 14
            height: 16
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 6.2); ctx.lineTo(7.0, 3.2); ctx.lineTo(10.0, 6.2)
                ctx.moveTo(4.0, 9.8); ctx.lineTo(7.0, 12.8); ctx.lineTo(10.0, 9.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: sizeMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.fontSizeChoices.indexOf(root.fontSize)
                root.fontSize = root.fontSizeChoices[(idx + 1) % root.fontSizeChoices.length]
            }
        }
    }

    // Reusable checkbox row component
    component StrokeCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 53
        width: 260
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4
            color: parent.checked ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick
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
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    StrokeCheck {
        y: 114
        label: "Show predictive completions"
        checked: root.showPredictiveCompletions
        onToggled: root.showPredictiveCompletions = !root.showPredictiveCompletions
    }
    StrokeCheck {
        y: 140
        label: "Use Wubi Hua input mode"
        checked: root.useWubiHua
        onToggled: root.useWubiHua = !root.useWubiHua
    }
    StrokeCheck {
        y: 166
        label: "Adjust word frequency"
        checked: root.adjustWordFrequency
        onToggled: root.adjustWordFrequency = !root.adjustWordFrequency
    }
    StrokeCheck {
        y: 192
        label: "Map number pad keys to letter keys"
        checked: root.mapNumpadToLetters
        onToggled: root.mapNumpadToLetters = !root.mapNumpadToLetters
    }
    StrokeCheck {
        y: 218
        label: "Use halfwidth punctuation"
        checked: root.useHalfwidthPunctuation
        onToggled: root.useHalfwidthPunctuation = !root.useHalfwidthPunctuation
    }
}

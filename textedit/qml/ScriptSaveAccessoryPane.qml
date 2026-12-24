import QtQuick
import Ambrosia

// Script Editor Save panel accessory pane (SEAccessoryView.nib, 303x154).
// Pixel-matched against macOS 27.3 Golden Gate Script Editor.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 303
    implicitHeight: 154
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool textFormatMode: false
    property var fileFormats: [" ", "Script", "Script Bundle", "Application", "Text"]
    property int fileFormatIndex: 0
    property var lineEndings: ["macOS / Unix (LF)", "Classic Mac (CR)", "Windows (CRLF)"]
    property int lineEndingsIndex: 0
    property var codeSignIdentities: ["", "Don't Code Sign", "Sign to Run Locally"]
    property int codeSignIndex: 0

    property bool showStartupScreen: false
    property bool stayOpenAfterRun: false
    property bool runOnly: false

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color popFill: dk ? "#353333" : "#ebebeb"
    readonly property color popPressed: dk ? "#444242" : "#dadada"
    readonly property color chkOff: dk ? "#393838" : "#e6e6e6"
    readonly property color chkOn: "#017aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // File Format row
    Text {
        x: 8
        y: 14
        width: 83
        height: 16
        text: "File Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 99
        y: 10
        width: 187.5
        height: 24
        radius: 6
        color: fmtMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.fileFormats[root.fileFormatIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: fmtChev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: fmtMa
            anchors.fill: parent
            onClicked: root.fileFormatIndex = (root.fileFormatIndex + 1) % root.fileFormats.length
        }
    }

    // Script / Application Options mode (default)
    Item {
        visible: !root.textFormatMode
        x: 0
        y: 42
        width: 303
        height: 64

        Text {
            x: 37.5
            y: 4
            width: 53.5
            height: 16
            text: "Options:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Repeater {
            model: [
                { label: "Show startup screen",         y: 4,  key: "showStartupScreen" },
                { label: "Stay open after run handler", y: 26, key: "stayOpenAfterRun" },
                { label: "Run-only",                    y: 48, key: "runOnly" }
            ]

            Item {
                x: 99
                y: modelData.y
                width: 187.5
                height: 16

                readonly property bool checked: root[modelData.key]

                Rectangle {
                    x: 0
                    y: 0
                    width: 16
                    height: 16
                    radius: 4.5
                    color: parent.checked ? root.chkOn : root.chkOff

                    Canvas {
                        anchors.fill: parent
                        visible: parent.parent.checked
                        property bool dark: root.dk
                        onDarkChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            if (!ctx) return
                            ctx.reset()
                            ctx.strokeStyle = "#ffffff"
                            ctx.lineWidth = 1.7
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(4.0, 8.2)
                            ctx.lineTo(6.8, 11.2)
                            ctx.lineTo(12.2, 5.0)
                            ctx.stroke()
                        }
                    }
                }

                Text {
                    x: 22
                    y: 0
                    height: 16
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textPrimary
                    verticalAlignment: Text.AlignVCenter
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root[modelData.key] = !root[modelData.key]
                }
            }
        }
    }

    // Text format Line Endings mode
    Item {
        visible: root.textFormatMode
        x: 0
        y: 42
        width: 303
        height: 24

        Text {
            x: 8
            y: 4
            width: 83
            height: 16
            text: "Line Endings:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 99
            y: 0
            width: 187.5
            height: 24
            radius: 6
            color: leMa.pressed ? root.popPressed : root.popFill

            Text {
                x: 11
                width: parent.width - 28
                anchors.verticalCenter: parent.verticalCenter
                text: root.lineEndings[root.lineEndingsIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.textControl
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }

            Canvas {
                id: leChev
                x: parent.width - 19
                y: 6.5
                width: 11
                height: 11
                property bool dark: root.dk
                onDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                    ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                    ctx.stroke()
                }
            }

            MouseArea {
                id: leMa
                anchors.fill: parent
                onClicked: root.lineEndingsIndex = (root.lineEndingsIndex + 1) % root.lineEndings.length
            }
        }
    }

    // Code Sign row
    Text {
        x: 22.5
        y: 124
        width: 68.5
        height: 16
        text: "Code Sign:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 99
        y: 120
        width: 187.5
        height: 24
        radius: 6
        color: csMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 11
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.codeSignIdentities[root.codeSignIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: csChev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2); ctx.lineTo(5.5, 1.1); ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8); ctx.lineTo(5.5, 9.9); ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: csMa
            anchors.fill: parent
            onClicked: root.codeSignIndex = (root.codeSignIndex + 1) % root.codeSignIdentities.length
        }
    }
}

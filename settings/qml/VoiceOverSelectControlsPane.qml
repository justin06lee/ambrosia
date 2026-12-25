// macOS 27.3 VoiceOver Quickstart "Select Controls" training pane (SelectingControls.nib, 726×540).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 540

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Select Controls"
    property bool cellGrid: false
    property bool solidLines: false
    property bool columnHeadings: false
    property bool rowHeadings: false
    property int docFormat: 0 // 0 = Rich text, 1 = Plain text

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 20; width: 686; height: 60
        color: "#cbd8ff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            font.variableAxes: ({ opsz: 38 })
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 85.5; width: 690; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 2.5, 0, h)
            if (root.dark) {
                grad.addColorStop(0.0, "#1e1e1e")
                grad.addColorStop(0.18, "#242424")
                grad.addColorStop(0.45, "#262626")
                grad.addColorStop(1.0, "#272727")
            } else {
                grad.addColorStop(0.0, "#cccccc")
                grad.addColorStop(0.15, "#dedede")
                grad.addColorStop(0.42, "#e7e7e7")
                grad.addColorStop(0.75, "#ebebeb")
                grad.addColorStop(1.0, "#ececec")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.5)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.5)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.5)
            ctx.quadraticCurveTo(1.0, 1.5, r + 1.0, 1.5)
            ctx.lineTo(w - r - 1.0, 1.5)
            ctx.quadraticCurveTo(w - 1.0, 1.5, w - 1.0, r + 1.5)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#e8e8e8"
                ctx.fillRect(r + 1.0, 0.0, w - 2 * r - 2.0, 0.5)
            }
        }
    }

    Rectangle {
        x: 40; y: 108; width: 646; height: 210
        color: "#ddfee9"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"
    }

    component VoCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 160

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked
                   ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                   : (root.dark ? "#343434" : "#dfdfdf")
            Canvas {
                id: chkMark
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#212121"
                    ctx.lineWidth = 1.8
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
            x: 23; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#252525"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component VoRadio: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 120

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked
                   ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                   : (root.dark ? "#343434" : "#dfdfdf")
            Rectangle {
                visible: parent.parent.checked
                width: 6; height: 6; radius: 3
                anchors.centerIn: parent
                color: root.dark ? "#e0e0e0" : "#212121"
            }
        }
        Text {
            x: 23; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dfdfdf" : "#252525"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 210; y: 340
        width: 159
        horizontalAlignment: Text.AlignRight
        text: "Show display options:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    VoCheck { x: 377.5; y: 340; label: "Cell grid"; checked: root.cellGrid; onToggled: root.cellGrid = !root.cellGrid }
    VoCheck { x: 377.5; y: 362; label: "Solid lines"; checked: root.solidLines; onToggled: root.solidLines = !root.solidLines }
    VoCheck { x: 377.5; y: 384; label: "Column headings"; checked: root.columnHeadings; onToggled: root.columnHeadings = !root.columnHeadings }
    VoCheck { x: 377.5; y: 406; label: "Row headings"; checked: root.rowHeadings; onToggled: root.rowHeadings = !root.rowHeadings }

    Text {
        x: 200; y: 443
        width: 169
        horizontalAlignment: Text.AlignRight
        text: "For new documents use:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    VoRadio { x: 377.5; y: 443; label: "Rich text"; checked: root.docFormat === 0; onToggled: root.docFormat = 0 }
    VoRadio { x: 377.5; y: 463; label: "Plain text"; checked: root.docFormat === 1; onToggled: root.docFormat = 1 }

    Canvas {
        id: botBar
        x: 18; y: 513.5; width: 690; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 0, 0, h - 2.5)
            if (root.dark) {
                grad.addColorStop(0.0, "#272727")
                grad.addColorStop(0.72, "#262626")
                grad.addColorStop(0.90, "#242424")
                grad.addColorStop(1.0, "#1e1e1e")
            } else {
                grad.addColorStop(0.0, "#ececec")
                grad.addColorStop(0.70, "#ececec")
                grad.addColorStop(0.85, "#eaeaea")
                grad.addColorStop(1.0, "#dadada")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.5)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.5)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.5)
            ctx.quadraticCurveTo(1.0, h - 1.5, r + 1.0, h - 1.5)
            ctx.lineTo(w - r - 1.0, h - 1.5)
            ctx.quadraticCurveTo(w - 1.0, h - 1.5, w - 1.0, h - r - 1.5)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#e8e8e8"
                ctx.fillRect(r + 1.0, h - 0.5, w - 2 * r - 2.0, 0.5)
            }
        }
    }
}

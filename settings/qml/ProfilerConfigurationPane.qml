// macOS 27.3 Graphics Profiler Configuration pane (QCProfileConfigurationView-view-403x302).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 403
    implicitHeight: 302
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var rows: []
    property var ageStatOptions: ["", "1 s", "5 s", "10 s", "30 s"]
    property int ageStatIndex: 0
    property string virtualScreen: "0"
    property bool includePurgeable: true
    property bool showCacheMisses: false
    property bool showPoolMisses: false
    property bool showDirtyRect: false

    // Top alternating 16pt table: 403x256 with 1pt border
    Rectangle {
        x: 0
        y: 0
        width: 403
        height: 256
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 16
                Rectangle {
                    x: 0
                    y: index * 16
                    width: parent.width
                    height: 16
                    color: index % 2 === 0
                        ? (root.dark ? "#1e1e1e" : "#ffffff")
                        : (root.dark ? "#2c2c2c" : "#f4f5f5")

                    Text {
                        visible: index < root.rows.length
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.rows.length ? String(root.rows[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 10
                        font.variableAxes: ({ opsz: 10 })
                        color: root.dark ? "#e6e6e6" : "#1d1d1d"
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    // Row 1 controls (y ~ 260..281)
    Text {
        x: 112
        y: 263.5
        text: "Age stats:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Small NSComboBox: x=163.5..215.5 (w=52), y=261.5..279.5 (h=18), r=5
    Rectangle {
        id: ageCombo
        x: 163.5
        y: 261.5
        width: 52
        height: 18
        radius: 5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        Text {
            x: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.ageStatOptions[root.ageStatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        // Inner disclosure pill: x=32.5..48 (w=15.5), y=4.5..13.5 (h=9), r=3
        Rectangle {
            x: 32.5
            y: 4.5
            width: 15.5
            height: 9
            radius: 3
            color: root.dark ? "#323232" : "#ececec"

            Canvas {
                id: comboChevron
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e6e6e6" : "#222222"
                    ctx.lineWidth = 1.25
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.75, 3.25)
                    ctx.lineTo(7.75, 6.25)
                    ctx.lineTo(10.75, 3.25)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { comboChevron.requestPaint() }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.ageStatIndex = (root.ageStatIndex + 1) % root.ageStatOptions.length
        }
    }

    Text {
        x: 223
        y: 263.5
        text: "Virtual Screen:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ opsz: 10 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Small NSTextField: x=294.5..316.5 (w=22), y=260..281 (h=21), r=5
    Rectangle {
        x: 294.5
        y: 260
        width: 22
        height: 21
        radius: 5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.margins: 3
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.virtualScreen
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ opsz: 10 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
            onTextEdited: root.virtualScreen = text
        }
    }

    // Helper small 12x12 checkbox component inline
    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 14
        width: 16 + lbl.implicitWidth

        Rectangle {
            id: box
            x: 0
            y: 1
            width: 12
            height: 12
            radius: 3
            color: parent.checked
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.0, 6.2)
                    ctx.lineTo(5.2, 8.6)
                    ctx.lineTo(9.2, 3.6)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chk.requestPaint() }
                }
            }
        }

        Text {
            id: lbl
            x: 16
            y: 1
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 9
            font.variableAxes: ({ opsz: 9 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    SmallCheck {
        x: 323.5
        y: 263.5
        label: "Inc. Purgeable"
        checked: root.includePurgeable
        onToggled: root.includePurgeable = !root.includePurgeable
    }

    // Row 2 checkboxes (y=284.5 -> box y=285.5..297.5)
    SmallCheck {
        x: 102
        y: 284.5
        label: "Show Cache Misses"
        checked: root.showCacheMisses
        onToggled: root.showCacheMisses = !root.showCacheMisses
    }

    SmallCheck {
        x: 213.5
        y: 284.5
        label: "Show Pool Misses"
        checked: root.showPoolMisses
        onToggled: root.showPoolMisses = !root.showPoolMisses
    }

    SmallCheck {
        x: 316.5
        y: 284.5
        label: "Show Dirty Rect"
        checked: root.showDirtyRect
        onToggled: root.showDirtyRect = !root.showDirtyRect
    }
}

// macOS 26 Graphics Profiler Configuration pane (QCProfileConfigurationView-view-403x302).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 403
    implicitHeight: 302
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var rows: []
    property var ageStatOptions: ["", "1 s", "5 s", "10 s", "30 s"]
    property int ageStatIndex: 0
    property string virtualScreen: ""
    property bool includePurgeable: false
    property bool showCacheMisses: false
    property bool showPoolMisses: false
    property bool showDirtyRect: false

    // Top alternating 16pt table: 403x255 with 1pt border
    Rectangle {
        x: 0
        y: 0
        width: 403
        height: 255
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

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
                        : (root.dark ? "#292929" : "#f4f5f5")

                    Text {
                        visible: index < root.rows.length
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: index < root.rows.length ? String(root.rows[index]) : ""
                        font.family: Theme.uiFont
                        font.pixelSize: 10
                        color: root.dark ? "#e6e6e6" : "#1d1d1d"
                        renderType: Text.QtRendering
                    }
                }
            }
        }
    }

    // Row 1 controls (y ~ 260..281)
    Text {
        x: 112
        y: 263
        text: "Age stats:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Bold
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Small NSComboBox: x=163.5..215.5 (w=52), y=261..279 (h=18), r=5
    Rectangle {
        id: ageCombo
        x: 163.5
        y: 261
        width: 52
        height: 18
        radius: 5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            x: 5
            anchors.verticalCenter: parent.verticalCenter
            text: root.ageStatOptions[root.ageStatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e6e6e6" : "#1d1d1d"
            renderType: Text.QtRendering
        }

        // Inner disclosure pill: x=32.5..48 (w=15.5), y=4.5..13.5 (h=9), r=3
        Rectangle {
            x: 32.5
            y: 4.5
            width: 15.5
            height: 9
            radius: 3
            color: root.dark ? "#2b2b2b" : "#e8e8e8"

            Canvas {
                id: comboChevron
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e2e2e2" : "#1f1f1f"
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
        y: 263
        text: "Virtual Screen:"
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Bold
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Small NSTextField: x=294.5..316.5 (w=22), y=259..281 (h=22), r=5
    Rectangle {
        x: 294.5
        y: 259
        width: 22
        height: 22
        radius: 5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.margins: 3
            verticalAlignment: TextInput.AlignVCenter
            text: root.virtualScreen
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#fafafa" : "#060606"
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
            color: root.dark ? "#343434" : "#dedede"

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#ffffff" : "#1d1d1d"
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
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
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

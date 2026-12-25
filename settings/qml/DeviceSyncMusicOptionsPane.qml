// macOS 27.3 Finder Device Sync music & accessibility options pane (DeviceOptionsShuffleViewController.nib 720×371 pt).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 720
    implicitHeight: 371

    property bool dark: Theme.dark
    property bool isDark: dark
    property bool manuallyManage: true
    property bool syncOnlyChecked: true
    property bool convertHigherBitrate: true
    property var bitrates: ["128 kbps AAC", "192 kbps AAC", "256 kbps AAC"]
    property int bitrateIndex: 0
    property bool enableSoundCheck: true
    property bool enableDiskUse: true
    property bool enableVoiceOver: true
    property var languages: []
    property int languageIndex: -1
    property bool limitVolume: true
    property real maxVolume: 0.5
    property bool preventVolumeChanges: true
    signal configureAccessibilityClicked()
    signal resetWarningsClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    component OptionCheck: Item {
        property bool checked: true
        property string label: ""
        signal toggled()
        height: 16
        width: 340

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: parent.checked
                ? (root.isDark ? "#3d3d3d" : "#d3d3d3")
                : (root.isDark ? "#343434" : "#dedede")

            Canvas {
                id: chkCanvas
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.2)
                    ctx.lineTo(11.8, 4.9)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 0
        y: 0
        width: 126.5
        text: "Options:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    OptionCheck {
        x: 136.5
        y: 0
        checked: root.manuallyManage
        label: "Manually manage music"
        onToggled: root.manuallyManage = !root.manuallyManage
    }

    OptionCheck {
        x: 136.5
        y: 24
        checked: root.syncOnlyChecked
        label: "Sync only checked songs"
        onToggled: root.syncOnlyChecked = !root.syncOnlyChecked
    }

    OptionCheck {
        x: 136.5
        y: 48
        checked: root.convertHigherBitrate
        label: "Convert higher bit rate songs to"
        onToggled: root.convertHigherBitrate = !root.convertHigherBitrate
    }

    Rectangle {
        x: 152.5
        y: 68
        width: 134.5
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.bitrates[root.bitrateIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: bitChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.bitrateIndex = (root.bitrateIndex + 1) % root.bitrates.length
        }
    }

    OptionCheck {
        x: 136.5
        y: 100
        checked: root.enableSoundCheck
        label: "Enable Sound Check"
        onToggled: root.enableSoundCheck = !root.enableSoundCheck
    }

    OptionCheck {
        x: 136.5
        y: 124
        checked: root.enableDiskUse
        label: "Enable disk use"
        onToggled: root.enableDiskUse = !root.enableDiskUse
    }

    OptionCheck {
        x: 136.5
        y: 148
        checked: root.enableVoiceOver
        label: "Enable VoiceOver"
        onToggled: root.enableVoiceOver = !root.enableVoiceOver
    }

    Text {
        x: 156.5
        y: 172
        text: "Language:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 228
        y: 172
        width: 57.5
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            visible: root.languageIndex >= 0 && root.languageIndex < root.languages.length
            x: 10
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: visible ? root.languages[root.languageIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: langChev
            x: parent.width - 20.5
            y: 4
            width: 14
            height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0)
                ctx.lineTo(6.5, 13.0)
                ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.languages.length > 0)
                    root.languageIndex = (root.languageIndex + 1) % root.languages.length
            }
        }
    }

    Text {
        x: 156.5
        y: 204
        width: 479
        text: "Select the language for your status messages and playlists. VoiceOver will automatically\nselect the spoken language for your songs and artists."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    OptionCheck {
        x: 136.5
        y: 240
        checked: root.limitVolume
        label: "Limit maximum volume"
        onToggled: root.limitVolume = !root.limitVolume
    }

    // Volume limit slider (track 256x6, white capsule knob 20x16)
    Item {
        id: volSlider
        x: 152.5
        y: 262
        width: 256
        height: 16

        Rectangle {
            x: 0
            y: 5.0
            width: parent.width
            height: 6.0
            radius: 3.0
            color: root.isDark ? "#343434" : "#dedede"
        }

        Rectangle {
            x: 0
            y: 5.0
            width: Math.max(6.0, root.maxVolume * (parent.width - 20) + 10)
            height: 6.0
            radius: 3.0
            color: root.isDark ? "#505050" : "#bdbdbd"
        }

        Rectangle {
            x: root.maxVolume * (parent.width - 20)
            y: 0
            width: 20
            height: 16
            radius: 8
            color: "#ffffff"
            border.width: root.isDark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: function(m) { root.maxVolume = Math.max(0, Math.min(1, (m.x - 10) / (volSlider.width - 20))) }
            onPositionChanged: function(m) {
                if (pressed) root.maxVolume = Math.max(0, Math.min(1, (m.x - 10) / (volSlider.width - 20)))
            }
        }
    }

    OptionCheck {
        x: 152.5
        y: 280
        checked: root.preventVolumeChanges
        label: "Prevent changes to volume limit"
        onToggled: root.preventVolumeChanges = !root.preventVolumeChanges
    }

    Rectangle {
        x: 136.5
        y: 311
        width: 172.5
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Configure Accessibility..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.configureAccessibilityClicked()
        }
    }

    Rectangle {
        x: 136.5
        y: 345
        width: 172.5
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Reset Warnings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetWarningsClicked()
        }
    }
}

// macOS 27.3 Notes random folder generator utility pane (ICMRandomNoteWindowController-view-384x312).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 384
    implicitHeight: 312

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property int accountIndex: 1
    property int languageIndex: 1
    property bool hipsterEnabled: false
    property real foldersVal: 0.046
    property real maxDepthVal: 0.250
    property real minWordsVal: 0.445
    property real maxWordsVal: 0.445
    property int foldersCount: 0
    property int maxDepthCount: 0
    property int minWordsCount: 0
    property int maxWordsCount: 0
    signal loadDefaultsClicked()
    signal generateFoldersClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Section 1: General
    Text {
        x: 31; y: 19
        text: "General"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#e0e0e0" : "#242424"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20; y: 32; width: 344; height: 96; radius: 12
        color: root.dark ? "#252525" : "#eeeeee"

        Text {
            x: 8; y: 9.5; width: 64
            horizontalAlignment: Text.AlignRight
            text: "Accounts"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        // Accounts segmented control
        Rectangle {
            x: 80; y: 8; width: 114.5; height: 24; radius: 6
            color: root.dark ? "#363636" : "#dcdcdc"

            Rectangle {
                x: root.accountIndex === 0 ? 0 : 60.5
                y: 0
                width: root.accountIndex === 0 ? 60.5 : 54
                height: 24
                radius: 6
                color: root.dark ? "#505050" : "#c0c0c0"
            }

            Text {
                x: 0; width: 60.5; height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "iCloud"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            Text {
                x: 60.5; width: 54; height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Local"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: function(m) { root.accountIndex = (m.x < 60.5) ? 0 : 1 }
            }
        }

        Text {
            x: 8; y: 41.5; width: 64
            horizontalAlignment: Text.AlignRight
            text: "Language"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        // Language segmented control
        Rectangle {
            x: 80; y: 40; width: 188; height: 24; radius: 6
            color: root.dark ? "#363636" : "#dcdcdc"

            Rectangle {
                x: root.languageIndex === 0 ? 0 : 94
                y: 0; width: 94; height: 24; radius: 6
                color: root.dark ? "#505050" : "#c0c0c0"
            }

            Text {
                x: 0; width: 94; height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "English"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            Text {
                x: 94; width: 94; height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "International"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: function(m) { root.languageIndex = (m.x < 94) ? 0 : 1 }
            }
        }

        // Hipster checkbox
        Rectangle {
            x: 80; y: 72; width: 16; height: 16; radius: 4
            color: root.dark ? "#3a3a3a" : "#d7d7d7"

            Canvas {
                id: hipChk
                anchors.fill: parent
                visible: root.hipsterEnabled
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.hipsterEnabled = !root.hipsterEnabled
            }
        }

        Text {
            x: 102; y: 72
            text: "Hipster"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }
    }

    // Section 2: Folder Generator
    Text {
        x: 31; y: 135
        text: "Folder Generator"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#e0e0e0" : "#242424"
        renderType: Text.NativeRendering
    }

    component GenSliderRow: Item {
        property string label: ""
        property real value: 0.5
        property int countText: 0
        property real trackX: 86
        property real trackW: 204
        property bool showTicks: false
        property int tickCount: 10
        signal valueEdited(real v)
        width: 344; height: 29

        Text {
            x: 0; width: trackX - 6
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: parent.trackX
            y: 11.5
            width: parent.trackW
            height: 6
            radius: 3
            color: root.dark ? "#3a3a3a" : "#d7d7d7"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.round(parent.parent.value * (parent.width - 20)) + 10)
                height: parent.height
                radius: 3
                color: root.dark ? "#555555" : "#b9b9b9"
            }
        }

        Repeater {
            model: parent.showTicks ? parent.tickCount : 0
            delegate: Rectangle {
                required property int index
                x: parent.trackX + 9 + index * ((parent.trackW - 18) / (parent.tickCount - 1))
                y: 21
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5f5d5d" : "#b7b7b7"
            }
        }

        Rectangle {
            x: parent.trackX + Math.round(parent.value * (parent.trackW - width))
            y: 6.5
            width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#dcdcdc"
        }

        Text {
            x: 294; width: 20
            anchors.verticalCenter: parent.verticalCenter
            text: String(parent.countText)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            x: parent.trackX; y: 0; width: parent.trackW; height: parent.height
            cursorShape: Qt.PointingHandCursor
            function upd(mx) {
                var v = Math.max(0, Math.min(1, (mx - 10) / (width - 20)))
                parent.valueEdited(v)
            }
            onPressed: function(m) { upd(m.x) }
            onPositionChanged: function(m) { if (pressed) upd(m.x) }
        }
    }

    Rectangle {
        x: 20; y: 148; width: 344; height: 124; radius: 12
        color: root.dark ? "#252525" : "#eeeeee"

        GenSliderRow {
            x: 0; y: 4
            label: "Folders"
            value: root.foldersVal
            countText: root.foldersCount
            trackX: 86; trackW: 204
            onValueEdited: function(v) { root.foldersVal = v; root.foldersCount = Math.round(v * 20) }
        }

        GenSliderRow {
            x: 0; y: 33
            label: "Max Depth"
            value: root.maxDepthVal
            countText: root.maxDepthCount
            trackX: 86; trackW: 204
            onValueEdited: function(v) { root.maxDepthVal = v; root.maxDepthCount = Math.round(v * 10) }
        }

        GenSliderRow {
            x: 0; y: 62
            label: "Min Words"
            value: root.minWordsVal
            countText: root.minWordsCount
            trackX: 84.5; trackW: 205.5
            showTicks: true
            onValueEdited: function(v) { root.minWordsVal = v; root.minWordsCount = Math.round(v * 10) }
        }

        GenSliderRow {
            x: 0; y: 91
            label: "Max Words"
            value: root.maxWordsVal
            countText: root.maxWordsCount
            trackX: 88; trackW: 202
            showTicks: true
            onValueEdited: function(v) { root.maxWordsVal = v; root.maxWordsCount = Math.round(v * 10) }
        }
    }

    // Load Defaults muted action
    Text {
        x: 24; y: 273
        text: "Load Defaults"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#616060" : "#b8b8b8"
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.loadDefaultsClicked()
        }
    }

    // Generate Folders button
    Rectangle {
        x: 128; y: 268; width: 128.5; height: 24; radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Rectangle {
            x: 4; y: 0; width: parent.width - 8; height: 4
            color: root.dark ? "#363636" : "#dcdcdc"
        }

        Text {
            anchors.centerIn: parent
            text: "Generate Folders"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.generateFoldersClicked()
        }
    }
}

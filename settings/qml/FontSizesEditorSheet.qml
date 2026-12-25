// macOS 27.3 Font Panel Edit Font Sizes sheet (NSFontPanel.nib, 366×205).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 366
    implicitHeight: 205

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool fixedList: false
    property bool adjustableSlider: false
    property var fontSizes: []
    property int selectedIndex: -1
    property string newSizeText: ""
    property string maxSizeText: "72"
    property string minSizeText: "9"
    property real sliderValue: 0.14
    signal addSizeClicked(string sizeText)
    signal removeSizeClicked(int index)
    signal resetSizesClicked()
    signal doneClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20.5
        text: "Display Font Sizes as:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    // Checkboxes (unchecked in default reference state, interactive)
    Item {
        x: 40
        y: 44
        width: 140
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.fixedList
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chkFixed
                anchors.fill: parent
                visible: root.fixedList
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
                    ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.2); ctx.lineTo(11.8, 4.9)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Fixed List"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.fixedList = !root.fixedList
        }
    }

    Item {
        x: 40
        y: 66
        width: 160
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.adjustableSlider
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: chkSlider
                anchors.fill: parent
                visible: root.adjustableSlider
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
                    ctx.moveTo(4.2, 8.3); ctx.lineTo(6.9, 11.2); ctx.lineTo(11.8, 4.9)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Adjustable Slider"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.adjustableSlider = !root.adjustableSlider
        }
    }

    // Center sizes list box
    Rectangle {
        x: 212
        y: 20
        width: 46
        height: 82
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.fontSizes
            delegate: Rectangle {
                width: ListView.view.width
                height: 18
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#060606")
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    Text {
        x: 130
        y: 112.5
        width: 77.5
        text: "New Size:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 211
        y: 104
        width: 48
        height: 27
        radius: 6.5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.newSizeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
            onTextEdited: root.newSizeText = text
        }
    }

    // + button
    Rectangle {
        x: 212
        y: 132
        width: 22
        height: 20
        radius: 5
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Canvas {
            id: plusCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#0d87ff" : "#0070f5"
                ctx.lineWidth = 1.35
                ctx.beginPath()
                ctx.moveTo(6.0, 9.5); ctx.lineTo(16.0, 9.5)
                ctx.moveTo(11.0, 4.5); ctx.lineTo(11.0, 14.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addSizeClicked(root.newSizeText)
        }
    }

    // - button
    Rectangle {
        x: 236
        y: 132
        width: 22
        height: 20
        radius: 5
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Canvas {
            id: minusCanvas
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#0d87ff" : "#0070f5"
                ctx.lineWidth = 1.35
                ctx.beginPath()
                ctx.moveTo(6.0, 9.5); ctx.lineTo(16.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeSizeClicked(root.selectedIndex)
        }
    }

    // Right column NSBox (x: 272.5, y: 14, w: 73.5, h: 139) clips Max top & Min bottom borders
    Item {
        x: 272.5
        y: 14
        width: 73.5
        height: 139
        clip: true

        Text {
            x: -10.5
            y: 7
            width: 34
            text: "Max:"
            horizontalAlignment: Text.AlignRight
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 27
            y: -1
            width: 47
            height: 27
            radius: 6.5
            color: root.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#333333" : "#d1d1d1"

            TextInput {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                text: root.maxSizeText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#fafafa" : "#060606"
                renderType: Text.NativeRendering
                onTextEdited: root.maxSizeText = text
            }
        }

        // Vertical slider
        Item {
            id: vSlider
            x: 43
            y: 31
            width: 16
            height: 81

            Rectangle {
                x: 5.0
                y: 0
                width: 6
                height: parent.height
                radius: 3
                color: root.dark ? "#343434" : "#dedede"
            }

            Rectangle {
                x: 5.0
                y: (1.0 - root.sliderValue) * (parent.height - 20) + 14.5
                width: 6
                height: Math.max(0, parent.height - y)
                radius: 3
                color: root.dark ? "#515151" : "#bdbdbd"
            }

            Rectangle {
                x: 0
                y: (1.0 - root.sliderValue) * (parent.height - 20) + 5
                width: 16
                height: 19
                radius: 8
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#d4d4d4"
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: function(m) { root.sliderValue = Math.max(0, Math.min(1, 1.0 - (m.y - 10) / (vSlider.height - 20))) }
                onPositionChanged: function(m) {
                    if (pressed) root.sliderValue = Math.max(0, Math.min(1, 1.0 - (m.y - 10) / (vSlider.height - 20)))
                }
            }
        }

        Text {
            x: -10.5
            y: 120
            width: 34
            text: "Min:"
            horizontalAlignment: Text.AlignRight
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 27
            y: 113
            width: 47
            height: 27
            radius: 6.5
            color: root.dark ? "#161616" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#333333" : "#d1d1d1"

            TextInput {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                text: root.minSizeText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#fafafa" : "#060606"
                renderType: Text.NativeRendering
                onTextEdited: root.minSizeText = text
            }
        }
    }

    // Bottom buttons
    Rectangle {
        x: 20
        y: 173
        width: 82
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Reset Sizes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetSizesClicked()
        }
    }

    Rectangle {
        x: 272
        y: 173
        width: 74
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}

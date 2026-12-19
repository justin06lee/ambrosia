// macOS 26 Font Panel Edit Font Sizes sheet (NSFontPanel-win-366x205).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 366
    implicitHeight: 205

    property bool isDark: Theme.dark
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
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 20.5
        text: "Display Font Sizes as:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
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
            color: root.isDark ? "#343434" : "#dedede"

            Canvas {
                id: chkFixed
                anchors.fill: parent
                visible: root.fixedList
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#ffffff" : "#1d1d1d"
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
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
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
            color: root.isDark ? "#343434" : "#dedede"

            Canvas {
                id: chkSlider
                anchors.fill: parent
                visible: root.adjustableSlider
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#ffffff" : "#1d1d1d"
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
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.fontSizes
            delegate: Rectangle {
                width: ListView.view.width
                height: 18
                color: index === root.selectedIndex ? "#0064e1" : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#060606")
                    renderType: Text.QtRendering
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
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 211
        y: 104
        width: 48
        height: 27
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.newSizeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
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
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
        border.width: 1
        border.color: root.isDark ? "#292929" : "#e9e9e9"

        Canvas {
            id: plusCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#0d87ff" : "#0070f5"
                ctx.lineWidth = 1.4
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
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
        border.width: 1
        border.color: root.isDark ? "#292929" : "#e9e9e9"

        Canvas {
            id: minusCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#0d87ff" : "#0070f5"
                ctx.lineWidth = 1.4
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

    // Right column: Max, vertical slider, Min
    Text {
        x: 262
        y: 21
        width: 34
        text: "Max:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 300
        y: 14
        width: 46
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.maxSizeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.maxSizeText = text
        }
    }

    // Vertical slider
    Item {
        id: vSlider
        x: 315.5
        y: 45
        width: 16
        height: 81

        Rectangle {
            x: 5.5
            y: 0
            width: 4.5
            height: parent.height
            radius: 2.25
            color: root.isDark ? "#343434" : "#dedede"
        }

        Rectangle {
            x: 0
            y: (1.0 - root.sliderValue) * (parent.height - 20) + 5
            width: 16
            height: 19
            radius: 8
            color: "#ffffff"
            border.width: root.isDark ? 0 : 0.5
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
        x: 262
        y: 134
        width: 34
        text: "Min:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 300
        y: 127
        width: 46
        height: 26
        radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            text: root.minSizeText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.minSizeText = text
        }
    }

    // Bottom buttons
    Rectangle {
        x: 20
        y: 173
        width: 82
        height: 20
        radius: 5
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Reset Sizes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.doneClicked()
        }
    }
}

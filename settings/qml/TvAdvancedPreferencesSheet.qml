// TV App Advanced Preferences Sheet (macOS 26 TV_VAPreferences_NSWindowController-B8D-0N-5wS-win-500x500)
// 500x236 pt preferences sheet (cropped to opaque bounds): paired remotes reset,
// dialog warnings & TV Store cache resets, always-on-top video checkbox, and Help/Cancel/OK footer.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 236
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool keepVideoOnTop: true

    signal forgetRemotesClicked()
    signal resetWarningsClicked()
    signal resetCacheClicked()
    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnColor: dark ? "#303030" : "#e3e3e3"
    readonly property color dividerColor: dark ? "#393939" : "#dddddd"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color btnFgColor: dark ? "#dfdfdf" : "#232323"
    readonly property color checkBoxBg: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkTextColor: dark ? "#dddddd" : "#262626"

    onDarkChanged: checkCanvas.requestPaint()
    onKeepVideoOnTopChanged: checkCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Row 1: Remotes
    Text {
        x: 55
        y: 30.5
        text: "This Mac is not paired with any remotes:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 306.5; y: 24; width: 139; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Forget All Remotes"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgetRemotesClicked()
        }
    }

    // Divider 1 (x=20..480, y=59.5, h=1)
    Rectangle {
        x: 20; y: 59.5; width: 460; height: 1
        color: root.dividerColor
    }

    // Row 2: Reset all dialog warnings
    Text {
        x: 110.5
        y: 79
        text: "Reset all dialog warnings:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 271.5; y: 72.5; width: 119; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Reset Warnings"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetWarningsClicked()
        }
    }

    // Row 3: Reset TV Store cache
    Text {
        x: 130
        y: 111
        text: "Reset TV Store cache:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 271.5; y: 104.5; width: 119; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Reset Cache"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetCacheClicked()
        }
    }

    // Divider 2 (x=20..480, y=142.5, h=1)
    Rectangle {
        x: 20; y: 142.5; width: 460; height: 1
        color: root.dividerColor
    }

    // Row 4: Checkbox
    Rectangle {
        x: 93; y: 152; width: 16; height: 16; radius: 4
        color: root.checkBoxBg

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (!root.keepVideoOnTop) return
                ctx.strokeStyle = root.checkTextColor
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.7, 11.2)
                ctx.lineTo(12.0, 4.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.keepVideoOnTop = !root.keepVideoOnTop
        }
    }

    Text {
        x: 116
        y: 152.5
        text: "Keep video playback on top of all other windows"
        color: root.checkTextColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.keepVideoOnTop = !root.keepVideoOnTop
        }
    }

    // Full-width footer divider (x=0..500, y=175.5, h=1)
    Rectangle {
        x: 0; y: 175.5; width: 500; height: 1
        color: root.dividerColor
    }

    // Bottom-left Help button
    Rectangle {
        x: 20; y: 189; width: 24; height: 24; radius: 12
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "?"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Medium
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Cancel button
    Rectangle {
        x: 336; y: 189; width: 66; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // OK button
    Rectangle {
        x: 414; y: 189; width: 66; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "OK"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}

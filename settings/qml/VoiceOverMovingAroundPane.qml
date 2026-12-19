// macOS 26 VoiceOver Quickstart "Move Around the Screen" training pane (MovingAround-view-726x627).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 627

    property bool isDark: Theme.dark
    property string heading: "Move Around the Screen"
    property int commentsMode: 0 // 0 = Show all, 1 = Hide all
    property bool announceAlerts: false
    property bool speakSelectedText: false
    property bool speakUnderMouse: false
    signal learnMoreRequested()
    signal setOptionRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Blue header banner
    Rectangle {
        x: 20; y: 20; width: 686; height: 60
        color: "#cbd8ff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            color: root.isDark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }
    }

    // Top curved divider bar
    Canvas {
        id: topBar
        x: 18; y: 86; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.0)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.0)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.0)
            ctx.quadraticCurveTo(1.0, 1.0, r + 1.0, 1.0)
            ctx.lineTo(w - r - 1.0, 1.0)
            ctx.quadraticCurveTo(w - 1.0, 1.0, w - 1.0, r + 1.0)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()
        }
    }

    // Pastel green instruction well
    Rectangle {
        x: 40; y: 108; width: 646; height: 304
        color: "#ddfee9"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"
    }

    component VoRadio: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 160

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.checked
                   ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                   : (root.isDark ? "#343434" : "#dedede")
            Rectangle {
                visible: parent.parent.checked
                width: 6; height: 6; radius: 3
                anchors.centerIn: parent
                color: root.isDark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 23; anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component VoCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        height: 16
        width: 200

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.isDark ? "#343434" : "#dedede"
            Canvas {
                id: chkMark
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e1e1e1" : "#202020"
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
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 227; y: 440
        width: 70
        horizontalAlignment: Text.AlignRight
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    VoRadio {
        x: 305.5; y: 440; label: "Show all"
        checked: root.commentsMode === 0
        onToggled: root.commentsMode = 0
    }
    VoRadio {
        x: 305.5; y: 460; label: "Hide all"
        checked: root.commentsMode === 1
        onToggled: root.commentsMode = 1
    }

    Text {
        x: 227; y: 484
        width: 70
        horizontalAlignment: Text.AlignRight
        text: "Settings:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    VoCheck {
        x: 305.5; y: 484; label: "Announce alert messages"
        checked: root.announceAlerts
        onToggled: root.announceAlerts = !root.announceAlerts
    }
    VoCheck {
        x: 305.5; y: 506; label: "Speak selected text"
        checked: root.speakSelectedText
        onToggled: root.speakSelectedText = !root.speakSelectedText
    }
    VoCheck {
        x: 305.5; y: 528; label: "Speak text under the mouse"
        checked: root.speakUnderMouse
        onToggled: root.speakUnderMouse = !root.speakUnderMouse
    }

    // Bottom buttons
    Rectangle {
        x: 261.5; y: 563; width: 103; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Learn More..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }

    Rectangle {
        x: 376.5; y: 563; width: 88.5; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Set Option"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.setOptionRequested()
        }
    }

    // Bottom curved divider bar
    Canvas {
        id: botBar
        x: 18; y: 600.5; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.0)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.0)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.0)
            ctx.quadraticCurveTo(1.0, h - 1.0, r + 1.0, h - 1.0)
            ctx.lineTo(w - r - 1.0, h - 1.0)
            ctx.quadraticCurveTo(w - 1.0, h - 1.0, w - 1.0, h - r - 1.0)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()
        }
    }
}

import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string orientation: "Horizontal"
    property string fontSize: "36"
    property bool showPredictiveCompletions: true
    property bool useWubiHuaMode: true
    property bool adjustWordFrequency: false
    property bool mapNumberPadKeys: false
    property bool useHalfwidthPunctuation: true

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#424141" : "#dbdbdb"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 401
    implicitHeight: 427

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 51; y: 20; width: 140; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Candidate window:"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }

    // Orientation row
    Text {
        x: 63; y: 48; width: 76; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Orientation:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 144.5; y: 44; width: 109.5; height: 24; radius: 6
        color: oriMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.orientation; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 14
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: oriMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    // Font size row
    Text {
        x: 63; y: 82; width: 76; height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Font size:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.primaryInk
    }
    Rectangle {
        x: 144.5; y: 78; width: 109.5; height: 24; radius: 6
        color: fsMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: root.fontSize; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk }
        Canvas {
            anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 14
            property bool isDark: root.dark; onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2); ctx.lineTo(6, 2.2); ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8); ctx.lineTo(6, 11.8); ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }
        MouseArea { id: fsMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    component StrokeCheck: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 53; width: 260; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent; visible: parent.parent.checked
                property bool isDark: root.dark; onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkMark; ctx.lineWidth = 1.9; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.7)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: -0.5; height: 17; verticalAlignment: Text.AlignVCenter
            text: parent.label; font.family: Theme.uiFont; font.pixelSize: 13; color: root.bodyInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    StrokeCheck { y: 114; label: "Show predictive completions"; checked: root.showPredictiveCompletions; onToggled: root.showPredictiveCompletions = !root.showPredictiveCompletions }
    StrokeCheck { y: 140; label: "Use Wubi Hua input mode"; checked: root.useWubiHuaMode; onToggled: root.useWubiHuaMode = !root.useWubiHuaMode }
    StrokeCheck { y: 166; label: "Adjust word frequency"; checked: root.adjustWordFrequency; onToggled: root.adjustWordFrequency = !root.adjustWordFrequency }
    StrokeCheck { y: 192; label: "Map number pad keys to letter keys"; checked: root.mapNumberPadKeys; onToggled: root.mapNumberPadKeys = !root.mapNumberPadKeys }
    StrokeCheck { y: 218; label: "Use halfwidth punctuation"; checked: root.useHalfwidthPunctuation; onToggled: root.useHalfwidthPunctuation = !root.useHalfwidthPunctuation }
}

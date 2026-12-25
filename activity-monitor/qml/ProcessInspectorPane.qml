import QtQuick
import Ambrosia

// Activity Monitor Process Inspector pane, pixel-matched to macOS 27.3
// Activity Monitor.app ProcessInspector.nib (559×306 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string executablePath: "/usr/bin/ambrosia-shell"
    property string parentProcess: ""
    property string processGroup: ""
    property string cpuPercent: ""
    property string userName: ""
    property string recentHangs: ""
    property string realMemorySize: ""
    property string virtualMemorySize: ""
    property string sharedMemorySize: ""
    property string privateMemorySize: ""
    property int activeTab: 0
    signal revealExecutable()
    signal sampleRequested()
    signal quitRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color outerRim: dark ? "#454343" : "#ececec"
    readonly property color innerRim: dark ? "#363434" : "#f4f4f4"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color badgeFill: dark ? "#9c9b9b" : "#7f7f7f"

    implicitWidth: 559
    implicitHeight: 306

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Executable Path row
    Text { x: 18; y: 20; width: 92; height: 14; text: "Executable Path:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text {
        x: 119; y: 20; width: 398; height: 14
        text: root.matchNib ? "<Do Not Localize>" : root.executablePath
        textFormat: Text.PlainText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideMiddle
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Circular reveal-in-Finder arrow badge (525.5,20 12.5×12.5)
    Rectangle {
        x: 525.5; y: 20; width: 12.5; height: 12.5; radius: 6.25
        color: root.badgeFill
        Canvas {
            anchors.fill: parent
            property color arrowInk: root.ground
            onArrowInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = arrowInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 6.25); ctx.lineTo(8.8, 6.25)
                ctx.moveTo(6.4, 3.8); ctx.lineTo(9.0, 6.25); ctx.lineTo(6.4, 8.7)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.revealExecutable()
        }
    }

    // Two-column process metadata header
    Text { x: 18; y: 42; width: 87; height: 14; text: "Parent Process:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 106.5; y: 42; width: 171; height: 14; text: root.parentProcess; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 18; y: 64; width: 87; height: 14; text: "Process Group:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 106.5; y: 64; width: 434; height: 14; text: root.processGroup; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 18; y: 86; width: 87; height: 14; text: "% CPU:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 106.5; y: 86; width: 171; height: 14; text: root.cpuPercent; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    Text { x: 281.5; y: 42; width: 34; height: 14; text: "User:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 315.5; y: 42; width: 225; height: 14; text: root.userName; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 281.5; y: 86; width: 80; height: 14; text: "Recent hangs:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 362.5; y: 86; width: 178; height: 14; text: root.recentHangs; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    // Dual-rim NSTabView box (20,118 519×140 r=6)
    Rectangle {
        x: 20; y: 118; width: 519; height: 140; radius: 6
        color: root.outerRim
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5.5
            color: root.innerRim
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5
                color: root.cardFill
            }
        }
    }

    // Top tab-strip cutout pill (120.5,106.5 318×24 r=6)
    Rectangle {
        x: 120.5; y: 106.5; width: 318; height: 24; radius: 6
        color: root.ground

        Row {
            anchors.fill: parent
            visible: !root.matchNib
            Repeater {
                model: ["Memory", "Statistics", "Open Files and Ports"]
                Rectangle {
                    required property int index
                    required property string modelData
                    width: index === 2 ? 142 : 88
                    height: 24
                    radius: 6
                    color: root.activeTab === index ? root.btnFill : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData
                        color: root.ctlInk
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 12 })
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = index
                    }
                }
            }
        }
    }

    // Memory tab content
    Text { x: 41; y: 155; width: 116; height: 14; text: "Real Memory Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 159; y: 155; width: 180; height: 14; text: root.realMemorySize; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 41; y: 177; width: 116; height: 14; text: "Virtual Memory Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 159; y: 177; width: 180; height: 14; text: root.virtualMemorySize; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 41; y: 199; width: 116; height: 14; text: "Shared Memory Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 159; y: 199; width: 180; height: 14; text: root.sharedMemorySize; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 41; y: 221; width: 116; height: 14; text: "Private Memory Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 159; y: 221; width: 180; height: 14; text: root.privateMemorySize; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    // Bottom buttons
    Rectangle {
        x: 20; y: 266; width: 59; height: 20; radius: 6
        color: sampleMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Sample"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { id: sampleMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sampleRequested() }
    }
    Rectangle {
        x: 87; y: 266; width: 59; height: 20; radius: 6
        color: quitMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Quit"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
        MouseArea { id: quitMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.quitRequested() }
    }
}

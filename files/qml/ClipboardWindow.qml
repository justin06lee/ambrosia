import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Files

// Finder's Edit ▸ Show Clipboard live floating window, pixel-matched to
// macOS 27.3 Golden Gate Finder (488×365 pt: 32 pt title bar with left-aligned
// title after active traffic lights + 333 pt body and 20.5 pt left-aligned status bar).
Window {
    id: win

    property bool forceActive: false
    readonly property bool looksActive: active || forceActive
    readonly property Appearance appearance: Appearance {}
    readonly property int barHeight: 32

    width: 488
    height: 333 + barHeight
    minimumWidth: 320
    minimumHeight: 200
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: qsTr("Clipboard")

    onVisibleChanged: if (visible) App.decorate(win, Finder.infoRadius)
    Component.onCompleted: if (visible) App.decorate(win, Finder.infoRadius)

    Shortcut { enabled: !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: win.close() }

    Rectangle {
        id: shellMask
        anchors.fill: parent
        radius: Finder.infoRadius
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: shell
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: Finder.infoRadius
        color: App.dark ? "#1e1e1e" : "#ffffff"
        clip: true
        layer.enabled: !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shellMask
        }

        // 32 pt macOS 27.3 Finder Clipboard title bar
        Rectangle {
            id: titleBar
            width: parent.width
            height: win.barHeight
            topLeftRadius: Finder.infoRadius
            topRightRadius: Finder.infoRadius
            color: App.dark ? "#2c2b2a" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }

            TrafficLights {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                window: win
                zoomEnabled: true
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 84
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -0.5
                text: qsTr("Clipboard")
                textFormat: Text.PlainText
                color: win.looksActive
                    ? (App.dark ? "#a8a7a7" : "#646464")
                    : (App.dark ? "#7d7c7a" : "#a6a6a6")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 700
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, App.dark)
                renderType: Text.NativeRendering
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 0.5
                color: App.dark ? "#323232" : "#e8e8e8"
            }
        }

        ClipboardWindowPane {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: titleBar.bottom
            anchors.bottom: parent.bottom
            dark: App.dark
            clipText: FileOps.clipboardPreview
            clipImageUrl: FileOps.clipboardImageData
            statusText: FileOps.clipboardStatus
        }

        // Bottom-right resize handle.
        MouseArea {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: 14
            height: 14
            cursorShape: Qt.SizeFDiagCursor
            onPressed: win.startSystemResize(Qt.RightEdge | Qt.BottomEdge)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Finder.infoRadius
        color: "transparent"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (App.dark ? "#9a9a9a" : "#444444") : (App.dark ? "#474643" : "#d8d8d8")
        z: 999
    }
}

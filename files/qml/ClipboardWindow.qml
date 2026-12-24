import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Ambrosia
import Files

// Finder's Edit ▸ Show Clipboard live floating window (macOS 27.3).
Window {
    id: win

    readonly property bool looksActive: active
    readonly property Appearance appearance: Appearance {}
    readonly property int barHeight: 28

    width: 488
    height: 333 + barHeight
    minimumWidth: 320
    minimumHeight: 200
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: "Clipboard"

    onVisibleChanged: if (visible) App.decorate(win, Finder.infoRadius)
    Component.onCompleted: if (visible) App.decorate(win, Finder.infoRadius)

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: win.close() }

    Rectangle {
        id: shellMask
        anchors.fill: parent
        radius: Finder.infoRadius
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: shell
        anchors.fill: parent
        radius: Finder.infoRadius
        color: App.dark ? "#242222" : "#ffffff"
        clip: true
        layer.enabled: !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shellMask
        }

        // Title bar
        Rectangle {
            id: titleBar
            width: parent.width
            height: win.barHeight
            topLeftRadius: Finder.infoRadius
            topRightRadius: Finder.infoRadius
            color: App.dark ? "#312e2d" : "#f5f5f5"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }

            TrafficLights {
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                window: win
                zoomEnabled: false
            }

            Text {
                anchors.centerIn: parent
                text: "Clipboard"
                color: win.looksActive
                    ? (App.dark ? "#ececeb" : "#262626")
                    : (App.dark ? "#7d7c7a" : "#a6a6a6")
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: 600
                renderType: Text.NativeRendering
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: App.dark ? "#3a3837" : "#e5e5e5"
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

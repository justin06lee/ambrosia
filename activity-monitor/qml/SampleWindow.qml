import QtQuick
import QtQuick.Window
import Ambrosia
import ActivityMonitor

// Dedicated "Sample of <Process>" window, pixel-matched to macOS 27.3 Activity
// Monitor's Sample.nib (750×425 pt content + 32 pt titlebar + 350×116 pt wait sheet).
Window {
    id: win

    required property int pid
    required property var monitor
    readonly property var process: monitor ? (monitor.all.find(p => p.pid === win.pid) ?? null) : null
    property string processName: process ? process.name : ("PID " + pid)
    property bool looksActive: active || App.active
    readonly property int corner: Look.inspectorRadius

    width: 750
    height: 457
    minimumWidth: 640
    minimumHeight: 320
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: "Sample of " + processName

    function takeSample() {
        waitSheet.progress = 0.25;
        waitSheet.visible = true;
        sampleTimer.restart();
    }

    Timer {
        id: sampleTimer
        interval: 220
        onTriggered: {
            waitSheet.progress = 1.0;
            const out = Sampler.sampleProcess(win.pid);
            content.sampleText = out;
            const lines = out.split("\n").length;
            content.statusText = "Sampling process " + win.pid + " (" + lines + " lines)";
            waitSheet.visible = false;
        }
    }

    onVisibleChanged: {
        if (visible) {
            App.decorate(win, win.corner);
            Qt.callLater(App.shown, win, false);
        }
    }
    Component.onCompleted: takeSample()

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: win.takeSample() }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: win.corner
        color: Theme.dark ? "#242222" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#3e3e3e" : "#d8d8d8"
        clip: true

        // 32pt macOS 27.3 titlebar with TrafficLights and centered window title.
        Rectangle {
            id: titleBar
            x: 0
            y: 0
            width: parent.width
            height: 32
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Theme.dark ? "#312e2d" : "#ffffff"

            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }

            TrafficLights {
                x: 12
                y: 10
                window: win
            }

            Text {
                anchors.centerIn: parent
                text: win.title
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                color: Theme.dark ? "#a6a4a2" : "#565656"
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 0.5
                color: Theme.dark ? "#3a3837" : "#e8e8e8"
            }
        }

        SampleContent {
            id: content
            x: 0
            y: 32
            width: parent.width
            height: parent.height - 32
            activeControls: win.looksActive
            onRefreshRequested: win.takeSample()
            onSaveRequested: App.copy(content.sampleText)
            onSymbolicateRequested: content.statusText = "Symbols resolved for PID " + win.pid
            onHideSelectedRequested: content.statusText = "Filtered frame view"
        }

        SampleWaitSheet {
            id: waitSheet
            anchors.fill: parent
            activeControls: win.looksActive
            onCancelled: {
                sampleTimer.stop();
                waitSheet.visible = false;
            }
        }
    }
}

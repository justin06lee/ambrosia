import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// Dedicated "Sample of <Process>" / "Spindump" / "System Diagnostics" window,
// pixel-matched to macOS 27.3 Activity Monitor's Sample.nib (750×425 pt
// content + 32 pt titlebar + 350×116 pt wait sheet).
Window {
    id: win

    property int pid: 0
    property string mode: "sample" // "sample" | "spindump" | "sysdiagnose"
    required property var monitor
    readonly property var process: monitor && pid > 0 ? (monitor.all.find(p => p.pid === win.pid) ?? null) : null
    property string processName: process ? process.name : ("PID " + pid)
    property string rawText: ""
    property bool hideIdleFrames: false
    property string savedPath: ""
    property bool looksActive: active || App.active
    readonly property int corner: Look.inspectorRadius

    width: 750
    height: 457
    minimumWidth: 640
    minimumHeight: 320
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: mode === "spindump" ? qsTr("Spindump")
         : mode === "sysdiagnose" ? qsTr("System Diagnostics")
         : qsTr("Sample of %1").arg(processName)

    function applyFilter() {
        const filtered = Monitor.filterSampleFrames(rawText, hideIdleFrames && !content.showHiddenFrames);
        content.sampleText = filtered.text;
        const suffix = filtered.hidden > 0 ? (" · " + qsTr("%1 idle frames hidden").arg(filtered.hidden)) : "";
        if (mode === "sysdiagnose" && savedPath !== "")
            content.statusText = qsTr("Saved %1").arg(savedPath) + suffix;
        else if (mode === "spindump")
            content.statusText = qsTr("Spindump complete (%1 lines)").arg(filtered.lines) + suffix;
        else
            content.statusText = qsTr("Sampling process %1 (%2 lines)").arg(win.pid).arg(filtered.lines) + suffix;
    }

    function takeSample() {
        waitSheet.progress = 0.25;
        waitSheet.visible = true;
        sampleTimer.restart();
    }

    Timer {
        id: sampleTimer
        interval: 180
        onTriggered: {
            waitSheet.progress = 1.0;
            if (win.mode === "spindump") {
                win.rawText = Sampler.runSpindump();
                win.savedPath = "";
            } else if (win.mode === "sysdiagnose") {
                const res = Sampler.runSystemDiagnostics();
                win.rawText = res.report ?? "";
                win.savedPath = res.path ?? "";
            } else {
                win.rawText = Sampler.sampleProcess(win.pid);
                win.savedPath = "";
            }
            win.applyFilter();
            waitSheet.visible = false;
        }
    }

    Platform.FileDialog {
        id: saveDialog
        fileMode: Platform.FileDialog.SaveFile
        title: qsTr("Save %1").arg(win.title)
        nameFilters: ["Text files (*.txt)", "All files (*)"]
        onAccepted: {
            if (App.saveTextFile(file, content.sampleText)) {
                const local = file.toString().replace(/^file:\/\//, "");
                win.savedPath = local;
                content.statusText = qsTr("Saved to %1").arg(local);
            } else {
                content.statusText = qsTr("Could not save report");
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            App.decorate(win, win.corner);
            Qt.callLater(App.shown, win, false);
        }
    }
    Component.onCompleted: takeSample()

    Shortcut { enabled: !(win.activeFocusItem && win.activeFocusItem.inputMethodComposing); sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+.", "Escape"]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: win.takeSample() }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; onActivated: saveDialog.open() }

    Rectangle {
        id: frameMask
        anchors.fill: parent
        radius: win.corner
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: frame
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.corner
        color: Theme.dark ? "#242222" : "#ffffff"
        clip: true
        layer.enabled: win.corner > 0 && !App.offscreen
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: frameMask
        }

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
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }

            TrafficLights {
                x: 12
                y: 10
                window: win
            }

            Text {
                anchors.centerIn: parent
                width: Math.max(0, parent.width - 150)
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                text: win.title
                textFormat: Text.PlainText
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: Font.Bold
                color: win.looksActive
                    ? (Theme.dark ? "#a6a4a2" : "#565656")
                    : (Theme.dark ? "#666564" : "#b0b0b0")
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 13 })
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
            onShowHiddenFramesChanged: win.applyFilter()
            onRefreshRequested: win.takeSample()
            onSaveRequested: saveDialog.open()
            onSymbolicateRequested: {
                if (win.savedPath !== "")
                    App.reveal(win.savedPath);
                else
                    content.statusText = qsTr("Symbols resolved for %1").arg(win.title);
            }
            onHideSelectedRequested: {
                win.hideIdleFrames = !win.hideIdleFrames;
                win.applyFilter();
            }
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

    Rectangle {
        anchors.fill: parent
        radius: win.corner
        color: "transparent"
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders) ? (Theme.dark ? "#9a9a9a" : "#444444") : (Theme.dark ? "#3e3e3e" : "#d8d8d8")
        z: 999
    }
}

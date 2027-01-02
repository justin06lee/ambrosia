import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// A process's inspector, measured from macOS 27's: who it is (the file it
// runs, its parent, its group, its user, how much of a processor it has)
// over three tabs in a box: its memory, its counts, and its open files.
// Read again at each of the Sampler's readings; a process that has ended
// keeps its last numbers. Left out, not drawn dead: Sample, and what only
// a Mac's kernel counts (ports, Mach messages, system calls, hangs).
Window {
    id: win

    required property int pid
    // The main window: its readings say this process's name and share.
    required property var monitor
    property var about: ({})
    property string files: ""
    property string sampleText: ""
    property bool showingSample: false
    property bool gone: false
    property int tabIndex: 0
    readonly property var process: monitor.all.find(p => p.pid === win.pid) ?? null
    property string name: ""
    property real cpu: -1
    onProcessChanged: {
        if (process !== null) {
            name = process.name;
            cpu = process.cpu;
        }
    }

    signal inspectRequested(int pid)
    signal sampleRequested(int pid)

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    onActiveChanged: if (active) menusOpen = 0
    readonly property int corner: Look.inspectorRadius

    function refresh() {
        const read = Sampler.inspect(pid);
        if (read.gone) {
            gone = true;
            return;
        }
        about = read;
        if (tabIndex === 2)
            files = Sampler.openFiles(pid);
    }
    onTabIndexChanged: refresh()
    function takeKeys() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {}
    function quit() {
        if (!gone && pid > 1)
            alert.quit({ pid: pid, name: name, user: process?.user ?? "", uid: process?.uid ?? -1 });
    }

    // Taller with the open files, as a Mac's is. Set by hand, not bound: a
    // size the compositor hands the window would undo a binding.
    readonly property int wanted: tabIndex === 2 ? Look.inspectorHeight + 44 : Look.inspectorHeight
    onWantedChanged: {
        minimumHeight = Math.min(minimumHeight, wanted);
        maximumHeight = Math.max(maximumHeight, wanted);
        height = wanted;
        minimumHeight = wanted;
        maximumHeight = wanted;
    }
    width: Look.inspectorWidth
    height: Look.inspectorHeight
    minimumWidth: Look.inspectorWidth
    maximumWidth: Look.inspectorWidth
    minimumHeight: Look.inspectorHeight
    maximumHeight: Look.inspectorHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: name + " (" + pid + ")"

    readonly property Appearance appearance: Appearance {}
    Platform.MenuBar {
        Platform.Menu {
            title: qsTr("File")
            Platform.MenuItem { text: qsTr("Close"); shortcut: "Ctrl+W"; onTriggered: win.close() }
        }
        Platform.Menu {
            title: qsTr("Window")
            Platform.MenuItem { text: qsTr("Minimize"); shortcut: "Ctrl+M"; onTriggered: win.showMinimized() }
        }
    }
    Connections {
        target: Sampler
        function onSampled() {
            win.refresh();
        }
    }
    Component.onCompleted: {
        if (process !== null) {
            name = process.name;
            cpu = process.cpu;
        }
        refresh();
        visible = true;
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.inspectorRadius);
            Qt.callLater(() => App.shown(win, true));
        }
    }
    function copySummary() {
        const out = [
            qsTr("Process:") + " " + win.name + " (" + win.pid + ")",
            qsTr("Executable Path:") + " " + (win.about.exe ?? ""),
            qsTr("Parent Process:") + " " + (win.about.parent ?? ""),
            qsTr("User:") + " " + (win.about.user ?? ""),
            qsTr("Process Group:") + " " + (win.about.group ?? ""),
            qsTr("% CPU:") + " " + (win.gone ? "" : Monitor.percent(win.cpu, 2)),
            qsTr("Real Memory Size:") + " " + Monitor.bytes(win.about.rss),
            qsTr("Virtual Memory Size:") + " " + Monitor.bytes(win.about.vsize),
            qsTr("Shared Memory Size:") + " " + Monitor.bytes(win.about.shared),
            qsTr("Private Memory Size:") + " " + Monitor.bytes(win.about.own),
            qsTr("Threads:") + " " + Monitor.count(win.about.threads),
            qsTr("CPU Time:") + " " + Monitor.cpuTime(win.about.cpuTime),
            qsTr("Context Switches:") + " " + Monitor.count(win.about.switches),
            qsTr("Faults:") + " " + Monitor.count(win.about.faults),
            qsTr("Disk I/O:") + " " + Monitor.bytes((win.about.readBytes ?? 0) + (win.about.writeBytes ?? 0)),
        ].join("\n");
        App.copy(out);
    }
    function copySelectionOrSummary() {
        if (win.showingSample && sampleEdit.selectedText.length > 0) {
            sampleEdit.copy();
            return;
        }
        if (win.tabIndex === 2 && lines.selectedText.length > 0) {
            lines.copy();
            return;
        }
        if (win.showingSample && win.sampleText.length > 0) {
            App.copy(win.sampleText);
            return;
        }
        copySummary();
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close(); onActivatedAmbiguously: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized(); onActivatedAmbiguously: win.showMinimized() }
    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; onActivated: win.copySelectionOrSummary(); onActivatedAmbiguously: win.copySelectionOrSummary() }
    Shortcut { sequences: ["Ctrl+1", "Meta+1"]; enabled: !win.showingSample; onActivated: win.tabIndex = 0 }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; enabled: !win.showingSample; onActivated: win.tabIndex = 1 }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; enabled: !win.showingSample; onActivated: win.tabIndex = 2 }

    Platform.Menu {
        id: factMenu
        property string valueText: ""
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Value")
            enabled: factMenu.valueText !== ""
            onTriggered: App.copy(factMenu.valueText)
        }
        Platform.MenuItem {
            text: qsTr("Copy Process Summary")
            onTriggered: win.copySummary()
        }
        Platform.MenuSeparator { visible: (win.about.exe ?? "") !== "" }
        Platform.MenuItem {
            text: qsTr("Reveal Executable in Files")
            visible: (win.about.exe ?? "") !== ""
            onTriggered: App.reveal(win.about.exe)
        }
    }
    Platform.Menu {
        id: textMenu
        property var edit: null
        onAboutToShow: win.menusOpen += 1
        onAboutToHide: win.menusOpen = Math.max(0, win.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy")
            enabled: textMenu.edit !== null && textMenu.edit.selectedText.length > 0
            onTriggered: textMenu.edit.copy()
        }
        Platform.MenuItem {
            text: qsTr("Select All")
            enabled: textMenu.edit !== null && textMenu.edit.text.length > 0
            onTriggered: textMenu.edit.selectAll()
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: textMenu.edit === sampleEdit ? qsTr("Copy Full Sample") : qsTr("Copy All Open Files")
            enabled: textMenu.edit !== null && textMenu.edit.text.length > 0
            onTriggered: App.copy(textMenu.edit.text)
        }
    }

    component Words: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: Theme.axesFor(11, Look.dark)
        color: Look.inspectorInk
        textFormat: Text.PlainText
        renderType: Text.NativeRendering
    }
    // Where what the names name begins: a Mac's place, or past the longest
    // name where our letters run wider than its.
    FontMetrics {
        id: letters
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: 400
        font.letterSpacing: Theme.trackingFor(11, text)
        font.variableAxes: ({ "opsz": 11 })
    }
    function past(names, least) {
        return Math.max(least, ...names.map(name => Math.ceil(letters.advanceWidth(name)) + 4));
    }
    readonly property real exeAt: past([qsTr("Executable Path:")], 98.5)
    readonly property real parentAt: past([qsTr("Parent Process:")], 88)
    readonly property real groupAt: past([qsTr("Process Group:")], 88.5)
    readonly property real memoryAt: past([qsTr("Virtual Memory Size:"), qsTr("Private Memory Size:")], 117)
    readonly property real countsAt: past([qsTr("Context Switches:")], 101)

    // A name and, at `at`, what it names; 22 a line.
    component Fact: Item {
        property string label
        property string value
        property real at: 88.5
        height: 22
        Words {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            horizontalAlignment: Text.AlignLeft
            text: parent.label
        }
        Words {
            anchors.left: parent.left
            anchors.leftMargin: parent.at
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: parent.value
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: {
                factMenu.valueText = String(parent.value ?? "");
                factMenu.open();
            }
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        radius: win.corner
        color: Look.inspectorGround
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Look.dark ? "#9a9a9a" : "#444444"

        Item {
            id: keys
            focus: true
            Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
                if (win.showingSample)
                    win.showingSample = false;
                else
                    win.close();
            }
        }

        // The title bar: the lights and the process's name and id.
        Rectangle {
            width: parent.width
            height: Look.titleBar
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.inspectorBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onTapped: win.takeKeys() }
        }
        Rectangle {
            y: Look.titleBar
            width: parent.width
            height: 0.5
            color: Look.inspectorBarRule
        }
        TrafficLights {
            anchors.left: parent.left
            anchors.leftMargin: 9
            y: 9
            window: win
            zoomable: true
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 84
            anchors.right: parent.right
            anchors.rightMargin: 16
            height: Look.titleBar
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            topPadding: 0.5
            elide: Text.ElideRight
            text: win.title
            style: Theme.text.headline
            font.weight: 700
            color: win.looksActive ? Look.inspectorTitle : Look.titleInactive
        }

        // Who it is.
        Fact {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 48.5
            width: 492
            at: win.exeAt
            label: qsTr("Executable Path:")
            value: win.about.exe ?? ""
        }
        // Show the file in Files.
        Item {
            visible: (win.about.exe ?? "") !== ""
            anchors.left: parent.left
            anchors.leftMargin: 525
            y: 52
            width: 14
            height: 14
            Glyph { anchors.centerIn: parent; name: "disc"; size: 15; color: Look.subtitle }
            Glyph { anchors.centerIn: parent; name: "arrowRight"; size: 10; color: Look.inspectorGround }
            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                onClicked: App.reveal(win.about.exe)
            }
        }
        Words { anchors.left: parent.left; anchors.leftMargin: 20.5; y: 70.5; height: 22; horizontalAlignment: Text.AlignLeft; verticalAlignment: Text.AlignVCenter; text: qsTr("Parent Process:") }
        Words {
            id: parentLink
            anchors.left: parent.left
            anchors.leftMargin: 20.5 + win.parentAt
            y: 70.5
            height: 22
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            text: win.about.parent ?? ""
            color: Look.link
            font.underline: true
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                enabled: (win.about.parentPid ?? 0) > 0
                onClicked: win.inspectRequested(win.about.parentPid)
            }
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: Math.max(283, 20.5 + win.parentAt + parentLink.implicitWidth + 24)
            y: 70.5
            height: 22
            spacing: 6
            Words { anchors.verticalCenter: parent.verticalCenter; text: qsTr("User:") }
            Words { anchors.verticalCenter: parent.verticalCenter; text: win.about.user ?? "" }
        }
        Fact {
            anchors.left: parent.left
            anchors.leftMargin: 20.5
            y: 92
            width: 500
            at: win.groupAt
            label: qsTr("Process Group:")
            value: win.about.group ?? ""
        }
        Fact {
            anchors.left: parent.left
            anchors.leftMargin: 20.5
            y: 114
            width: 250
            at: win.groupAt
            label: qsTr("% CPU:")
            value: win.gone ? "" : Monitor.percent(win.cpu, 2)
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 283
            y: 114.5
            height: 22
            spacing: 6
            Words { anchors.verticalCenter: parent.verticalCenter; text: qsTr("Recent hangs:") }
            Words {
                anchors.verticalCenter: parent.verticalCenter
                text: Monitor.count(win.about.hangs ?? 0)
            }
        }

        // The box, its three tabs astride its top edge.
        Rectangle {
            id: box
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 150
            height: parent.height - y - 48
            radius: 5
            color: Look.inspectorBox
            border.width: 0.5
            border.color: Look.inspectorBoxRim

            Column {
                visible: win.tabIndex === 0
                anchors.left: parent.left
                anchors.leftMargin: 23
                y: 33
                Repeater {
                    model: [
                        { label: qsTr("Real Memory Size:"), value: Monitor.bytes(win.about.rss) },
                        { label: qsTr("Virtual Memory Size:"), value: Monitor.bytes(win.about.vsize) },
                        { label: qsTr("Shared Memory Size:"), value: Monitor.bytes(win.about.shared) },
                        { label: qsTr("Private Memory Size:"), value: Monitor.bytes(win.about.own) },
                    ]
                    Fact {
                        required property var modelData
                        width: 420
                        at: win.memoryAt
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }
            Column {
                visible: win.tabIndex === 1
                anchors.left: parent.left
                anchors.leftMargin: 23
                y: 28
                Repeater {
                    model: [
                        { label: qsTr("Threads:"), value: Monitor.count(win.about.threads) },
                        { label: qsTr("CPU Time:"), value: Monitor.cpuTime(win.about.cpuTime) },
                        { label: qsTr("Context Switches:"), value: Monitor.count(win.about.switches) },
                        { label: qsTr("Faults:"), value: Monitor.count(win.about.faults) },
                    ]
                    Fact {
                        required property var modelData
                        width: 250
                        at: win.countsAt
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }
            Column {
                visible: win.tabIndex === 1
                anchors.left: parent.left
                anchors.leftMargin: 279
                y: 28
                Repeater {
                    model: [
                        { label: qsTr("Page Ins:"), value: Monitor.count(win.about.pageIns) },
                        { label: qsTr("Ports:"), value: Monitor.count(win.about.ports) },
                        { label: qsTr("System Calls:"), value: Monitor.count(win.about.syscalls) },
                        { label: qsTr("Disk I/O:"), value: Monitor.bytes((win.about.readBytes ?? 0) + (win.about.writeBytes ?? 0)) },
                    ]
                    Fact {
                        required property var modelData
                        width: 220
                        at: win.past([qsTr("System Calls:"), qsTr("Page Ins:")], 84)
                        label: modelData.label
                        value: modelData.value
                    }
                }
            }
            // Its open files: a descriptor, then what it is, as a Mac lists
            // them. Empty for a process the kernel won't show us.
            Rectangle {
                visible: win.tabIndex === 2
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 12
                y: 22
                height: parent.height - 34
                radius: 6
                color: Look.well
                border.width: 1
                border.color: Look.inspectorBoxRim
                Flickable {
                    id: listing
                    anchors.fill: parent
                    anchors.margins: 1
                    contentWidth: width
                    contentHeight: lines.implicitHeight + 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    acceptedButtons: Qt.NoButton // the mouse selects text
                    Controls.ScrollBar.vertical: ScrollThumb {}
                    TextEdit {
                        id: lines
                        anchors.left: parent.left
                        anchors.leftMargin: 5
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        y: 4
                        readOnly: true
                        selectByMouse: true
                        wrapMode: TextEdit.WrapAnywhere
                        text: win.files
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.variableAxes: ({ "opsz": 11 })
                        color: Look.statText
                        selectionColor: Theme.textHighlight
                        selectedTextColor: Look.statText
                        renderType: Text.NativeRendering
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onPressed: (mouse) => {
                                mouse.accepted = true;
                                textMenu.edit = lines;
                                textMenu.open();
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            id: segments
            readonly property var names: [qsTr("Memory"), qsTr("Statistics"), qsTr("Open Files and Ports")]
            readonly property var widths: [76.5, 86.5, 155]
            anchors.horizontalCenter: box.horizontalCenter
            y: box.y - 11.5
            width: tabsRow.width
            height: 24
            radius: 6
            color: Look.segments

            Row {
                id: tabsRow
                Repeater {
                    model: segments.names
                    Item {
                        id: segment
                        required property var modelData
                        required property int index
                        width: segments.widths[segment.index]
                        height: 24
                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 1
                            anchors.rightMargin: 1
                            anchors.topMargin: 1
                            anchors.bottomMargin: 1.5
                            radius: 5
                            visible: win.tabIndex === segment.index
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Look.dark ? "#8c8a8a" : "#dedede" }
                                GradientStop { position: 0.5; color: Look.dark ? "#605f5f" : "#dedede" }
                                GradientStop { position: 1.0; color: Look.dark ? "#888686" : "#d8d8d8" }
                            }
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 0.75
                                radius: 4.25
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: Look.dark ? "#5f5d5d" : "#fbfbfb" }
                                    GradientStop { position: 0.5; color: Look.dark ? "#585757" : "#f8f8f8" }
                                    GradientStop { position: 1.0; color: Look.dark ? "#616060" : "#f5f5f5" }
                                }
                            }
                        }
                        Text {
                            id: word
                            anchors.centerIn: parent
                            text: segment.modelData
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.weight: 400
                            font.letterSpacing: Theme.trackingFor(13, text)
                            font.variableAxes: Theme.axesFor(13, Look.dark)
                            color: Look.inspectorInk
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors.fill: parent
                            onPressed: win.tabIndex = segment.index
                        }
                    }
                }
            }
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: parent.height - 40
            spacing: 8
            PushButton {
                width: 59
                height: 20
                radius: 5
                textSize: 11
                visible: win.pid > 0
                enabled: !win.gone
                text: qsTr("Sample")
                onClicked: win.sampleRequested(win.pid)
            }
            PushButton {
                width: 59
                height: 20
                radius: 5
                textSize: 11
                visible: win.pid > 1
                enabled: !win.gone
                text: qsTr("Quit")
                onClicked: win.quit()
            }
        }

        // Sample output sheet overlay.
        Rectangle {
            visible: win.showingSample
            anchors.fill: parent
            radius: win.corner
            color: Look.dark ? "#99000000" : "#55000000"
            MouseArea { anchors.fill: parent }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 48
                height: parent.height - 64
                radius: 12
                color: Look.inspectorGround
                border.width: 1
                border.color: Look.inspectorBoxRim
                Label {
                    anchors.left: parent.left; anchors.leftMargin: 16
                    anchors.right: parent.right; anchors.rightMargin: 16
                    y: 12
                    elide: Text.ElideRight
                    text: qsTr("Sample of %1 (%2)").arg(win.name).arg(win.pid)
                    style: Theme.text.headline
                    font.weight: 600
                    color: Look.inspectorInk
                }
                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 16
                    anchors.right: parent.right; anchors.rightMargin: 16
                    y: 38
                    height: parent.height - 82
                    radius: 6
                    color: Look.well
                    border.width: 1
                    border.color: Look.inspectorBoxRim
                    Flickable {
                        id: sampleFlick
                        anchors.fill: parent
                        anchors.margins: 1
                        contentWidth: width
                        contentHeight: sampleEdit.implicitHeight + 8
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: ScrollThumb {}
                        TextEdit {
                            id: sampleEdit
                            anchors.left: parent.left; anchors.leftMargin: 6
                            anchors.right: parent.right; anchors.rightMargin: 6
                            y: 4
                            readOnly: true
                            selectByMouse: true
                            wrapMode: TextEdit.WrapAnywhere
                            text: win.sampleText
                            font.family: Theme.monoFont
                            font.pixelSize: 11
                            color: Look.statText
                            selectionColor: Theme.textHighlight
                            selectedTextColor: Look.statText
                            renderType: Text.NativeRendering
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.RightButton
                                onPressed: (mouse) => {
                                    mouse.accepted = true;
                                    textMenu.edit = sampleEdit;
                                    textMenu.open();
                                }
                            }
                        }
                    }
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    spacing: 8
                    PushButton {
                        width: 56; height: 22; radius: 5; textSize: 11
                        enabled: win.sampleText.length > 0
                        text: qsTr("Copy")
                        onClicked: App.copy(win.sampleText)
                    }
                    PushButton {
                        width: 68; height: 22; radius: 5; textSize: 11
                        text: qsTr("Refresh")
                        onClicked: win.sampleText = Sampler.sampleProcess(win.pid)
                    }
                    PushButton {
                        width: 60; height: 22; radius: 5; textSize: 11
                        primary: true
                        text: qsTr("Done")
                        onClicked: win.showingSample = false
                    }
                }
            }
        }

        Alert {
            id: alert
            anchors.fill: parent
            window: win
        }
    }
}

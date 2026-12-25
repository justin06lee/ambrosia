// macOS 27.3 Activity Monitor Process Inspector Statistics tab pane (ProcessInspector-Statistics_t0i1-513x164).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 513
    implicitHeight: 164

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string threadsCount: ""
    property string portsCount: ""
    property string cpuTime: ""
    property string contextSwitches: ""
    property string faultsCount: ""
    property string assertionsCount: ""
    property string pageIns: ""
    property string machMessagesIn: ""
    property string machMessagesOut: ""
    property string machSystemCalls: ""
    property string unixSystemCalls: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    component StatRow: Item {
        property string label: ""
        property string value: ""
        property int valX: 118
        width: 220
        height: 20

        Text {
            x: 0
            y: 0
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        Text {
            x: parent.valX
            y: 0
            width: parent.width - parent.valX
            text: parent.value
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
    }

    StatRow { x: 20; y: 20.5; label: "Threads:"; value: root.threadsCount }
    StatRow { x: 20; y: 42.5; label: "Ports:"; value: root.portsCount }
    StatRow { x: 20; y: 64.5; label: "CPU Time:"; value: root.cpuTime }
    StatRow { x: 20; y: 86.5; label: "Context Switches:"; value: root.contextSwitches }
    StatRow { x: 20; y: 108.5; label: "Faults:"; value: root.faultsCount }
    StatRow { x: 20; y: 130.5; label: "Assertions:"; value: root.assertionsCount }

    StatRow { x: 277; y: 20.5; valX: 130; label: "Page Ins:"; value: root.pageIns }
    StatRow { x: 277; y: 42.5; valX: 130; label: "Mach Messages In:"; value: root.machMessagesIn }
    StatRow { x: 277; y: 64.5; valX: 130; label: "Mach Messages Out:"; value: root.machMessagesOut }
    StatRow { x: 277; y: 86.5; valX: 130; label: "Mach System Calls:"; value: root.machSystemCalls }
    StatRow { x: 277; y: 108.5; valX: 130; label: "Unix System Calls:"; value: root.unixSystemCalls }
}

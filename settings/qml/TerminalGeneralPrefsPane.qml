// macOS 27.3 Terminal Settings General tab pane (TTAppPreferences-General_t0i0-667x572).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 667
    implicitHeight: 572

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property int startupMode: 0
    property var profiles: ["Built-in", "Basic", "Pro", "Homebrew"]
    property int startupProfileIndex: 0
    property var windowGroups: ["None"]
    property int startupGroupIndex: 0
    property int shellMode: 0
    property string customShellCommand: ""
    property var newWindowProfiles: ["Default Profile", "Same Profile"]
    property int newWindowProfileIndex: 0
    property var newWindowDirs: ["Default Working Directory", "Same Working Directory"]
    property int newWindowDirIndex: 0
    property int newTabProfileIndex: 0
    property int newTabDirIndex: 0
    property bool cmdNumberSwitchTabs: true

    signal settingChanged(string key, var value)
    signal helpRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component RadioItem: Item {
        id: ri
        property string label: ""
        property bool checked: false
        signal selected()
        x: 238
        width: 240
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: ri.checked
                   ? (root.dark ? "#484848" : "#e2e2e2")
                   : (root.dark ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: ri.checked
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
            }
        }

        Text {
            x: 22; y: 0.5
            text: ri.label
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ri.selected() }
    }

    component PopupField: Rectangle {
        id: pf
        property string label: ""
        signal triggered()
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            x: 11.5
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: pf.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        Canvas {
            id: pfChev
            width: 8; height: 12
            anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.dark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pf.triggered() }
    }

    Text { x: 80; y: 20.5; width: 150; horizontalAlignment: Text.AlignRight; text: "On startup, open:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }

    RadioItem { y: 20; label: "New window with profile:"; checked: root.startupMode === 0; onSelected: { root.startupMode = 0; root.settingChanged("startupMode", 0) } }
    PopupField {
        x: 261; y: 46; width: 200
        label: root.profiles[root.startupProfileIndex]
        onTriggered: { root.startupProfileIndex = (root.startupProfileIndex + 1) % root.profiles.length; root.settingChanged("startupProfileIndex", root.startupProfileIndex) }
    }

    RadioItem { y: 76; label: "Window group:"; checked: root.startupMode === 1; onSelected: { root.startupMode = 1; root.settingChanged("startupMode", 1) } }
    PopupField {
        x: 261; y: 109; width: 200
        label: root.windowGroups[root.startupGroupIndex]
        onTriggered: { root.startupGroupIndex = (root.startupGroupIndex + 1) % root.windowGroups.length; root.settingChanged("startupGroupIndex", root.startupGroupIndex) }
    }

    Text {
        x: 238; y: 143.5
        text: "Startup windows are only opened when there are no windows restored."
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Text { x: 80; y: 179.5; width: 150; horizontalAlignment: Text.AlignRight; text: "Shells open with:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    RadioItem { y: 179; label: "Default login shell"; checked: root.shellMode === 0; onSelected: { root.shellMode = 0; root.settingChanged("shellMode", 0) } }
    RadioItem { y: 201; label: "Command (complete path):"; checked: root.shellMode === 1; onSelected: { root.shellMode = 1; root.settingChanged("shellMode", 1) } }

    Rectangle {
        x: 260; y: 224; width: 388; height: 26; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.customShellCommand
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fafafa" : "#060606"
            selectByMouse: true; clip: true; renderType: Text.NativeRendering
            onTextEdited: { root.customShellCommand = text; root.settingChanged("customShellCommand", text) }
        }
    }

    Text { x: 60; y: 275; width: 170; horizontalAlignment: Text.AlignRight; text: "New windows open with:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    PopupField {
        x: 238; y: 271; width: 204.5
        label: root.newWindowProfiles[root.newWindowProfileIndex]
        onTriggered: { root.newWindowProfileIndex = (root.newWindowProfileIndex + 1) % root.newWindowProfiles.length; root.settingChanged("newWindowProfileIndex", root.newWindowProfileIndex) }
    }
    PopupField {
        x: 238; y: 299; width: 204.5
        label: root.newWindowDirs[root.newWindowDirIndex]
        onTriggered: { root.newWindowDirIndex = (root.newWindowDirIndex + 1) % root.newWindowDirs.length; root.settingChanged("newWindowDirIndex", root.newWindowDirIndex) }
    }

    Text { x: 60; y: 337; width: 170; horizontalAlignment: Text.AlignRight; text: "New tabs open with:"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    PopupField {
        x: 238; y: 333; width: 204.5
        label: root.newWindowProfiles[root.newTabProfileIndex]
        onTriggered: { root.newTabProfileIndex = (root.newTabProfileIndex + 1) % root.newWindowProfiles.length; root.settingChanged("newTabProfileIndex", root.newTabProfileIndex) }
    }
    PopupField {
        x: 238; y: 361; width: 204.5
        label: root.newWindowDirs[root.newTabDirIndex]
        onTriggered: { root.newTabDirIndex = (root.newTabDirIndex + 1) % root.newWindowDirs.length; root.settingChanged("newTabDirIndex", root.newTabDirIndex) }
    }

    Text {
        x: 238.5; y: 393.5
        text: "Escape sequence..."
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#d2d2d2" : "#3f3f3f"
        renderType: Text.NativeRendering
    }

    Item {
        x: 238; y: 415; width: 260; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.cmdNumberSwitchTabs ? (root.dark ? "#484848" : "#e2e2e2") : (root.dark ? "#3d3d3d" : "#ebebeb")
            Canvas {
                id: tabChkC
                anchors.fill: parent
                visible: root.cmdNumberSwitchTabs
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.7; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8); ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0.5
            text: "Use \u2318-1 through \u2318-9 to switch tabs"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.cmdNumberSwitchTabs = !root.cmdNumberSwitchTabs; root.settingChanged("cmdNumberSwitchTabs", root.cmdNumberSwitchTabs) }
        }
    }

    Rectangle {
        x: 623; y: 528; width: 24; height: 24; radius: 12
        color: root.dark ? "#363636" : "#efefef"
        Text { anchors.centerIn: parent; text: "?"; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); color: root.dark ? "#e0e0e0" : "#242424"; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpRequested() }
    }
}

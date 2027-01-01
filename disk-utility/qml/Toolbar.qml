import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import DiskUtility

// The toolbar, 66 tall, as macOS 26 Disk Utility's: the lights over the
// sidebar; the View button (the sidebar, and what it lists) and the app's
// name; from the right Info, Unmount or Mount, Restore, Erase, Partition,
// First Aid, and the Volume (+ | −) pill, each over its name, gray when it
// has nothing to do with what is chosen.
Item {
    id: toolbar

    required property var window
    // Where the part over the page begins.
    readonly property real start: window.sidebarShown ? (window.sidebarWidth !== undefined ? window.sidebarWidth : Look.sidebarWidth) : 0
    readonly property real viewX: Math.max(start + Look.viewAfterSidebar, Look.lightsX + 3 * Look.lightPitch + 6)

    height: Look.toolbar

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    // One button over its name.
    component Tool: Item {
        id: tool
        property string glyph
        property string name
        property bool usable: true
        property real glyphSize: 20
        property real slotWidth: Look.control
        signal clicked()
        readonly property bool front: toolbar.window.looksActive

        width: Math.max(slotWidth, label.implicitWidth)
        height: Look.toolbar

        Capsule {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.controlY
            width: Look.control
            Item {
                id: toolBtn
                width: Look.control
                height: Look.control
                activeFocusOnTab: tool.usable
                Accessible.role: Accessible.Button
                Accessible.name: tool.name
                Keys.onSpacePressed: (event) => { if (tool.usable) { tool.clicked(); event.accepted = true; } }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (tool.usable) { tool.clicked(); event.accepted = true; } }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (tool.usable) { tool.clicked(); event.accepted = true; } }
                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 30
                    radius: 15
                    color: Look.pressed
                    visible: area.pressed && tool.usable
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 30
                    radius: 15
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: toolBtn.activeFocus && tool.usable
                }
                Glyph {
                    anchors.centerIn: parent
                    name: tool.glyph
                    size: tool.glyphSize
                    color: tool.usable ? (tool.front ? Look.glyph : Look.glyphInactive) : (tool.front ? Look.glyphOff : Look.glyphOffInactive)
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    enabled: tool.usable
                    onClicked: tool.clicked()
                }
            }
        }
        Label {
            id: label
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.labelY - height / 2
            text: tool.name
            font.pixelSize: 11
            font.weight: 400
            color: tool.usable ? (tool.front ? Look.toolLabel : Look.toolLabelInactive) : (tool.front ? Look.toolLabelOff : Look.toolLabelOffInactive)
        }
    }

    // View: the sidebar's glyph and a chevron; a menu of what is listed.
    Item {
        id: view
        anchors.left: parent.left
        anchors.leftMargin: toolbar.viewX
        width: Look.viewWidth
        height: Look.toolbar
        Capsule {
            y: Look.controlY
            width: Look.viewWidth
            Item {
                id: viewBtn
                width: Look.viewWidth
                height: Look.control
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("View")
                Keys.onSpacePressed: (event) => { viewMenu.open(underView); event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } viewMenu.open(underView); event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } viewMenu.open(underView); event.accepted = true; }
                Keys.onDownPressed: (event) => { viewMenu.open(underView); event.accepted = true; }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 30
                    radius: 15
                    color: Look.pressed
                    visible: viewArea.pressed
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 6
                    height: 30
                    radius: 15
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                    visible: viewBtn.activeFocus
                }
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 8.5
                    anchors.verticalCenter: parent.verticalCenter
                    name: "sidebar"
                    size: 20
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                Glyph {
                    anchors.right: parent.right
                    anchors.rightMargin: 7.5
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronDown"
                    size: 10.5
                    color: toolbar.window.looksActive ? Look.glyph : Look.glyphInactive
                }
                Item { id: underView; y: Look.control + 4; width: 1; height: 1 }
                MouseArea {
                    id: viewArea
                    anchors.fill: parent
                    onClicked: viewMenu.open(underView)
                }
            }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.labelY - height / 2
            text: qsTr("View")
            font.pixelSize: 11
            font.weight: 400
            color: toolbar.window.looksActive ? Look.toolLabel : Look.toolLabelInactive
        }
    }
    Label {
        anchors.left: view.right
        anchors.leftMargin: Look.titleAfterView
        anchors.right: tools.left
        anchors.rightMargin: 12
        horizontalAlignment: Text.AlignLeft
        y: Look.controlY + Look.control / 2 - height / 2 - 0.5
        visible: width >= 60
        elide: Text.ElideRight
        text: qsTr("Disk Utility")
        font.pixelSize: 15
        font.weight: 700
        color: toolbar.window.looksActive ? Look.title : Look.titleInactive
    }

    Row {
        id: tools
        anchors.right: parent.right
        anchors.rightMargin: Look.edge
        spacing: Look.toolGap

        // Volume (+ | −) segmented pill.
        Item {
            id: volumeTool
            readonly property bool front: toolbar.window.looksActive
            // APFS volume add/remove is not available on Linux/UDisks2; keep the control
            // in place so the toolbar layout matches macOS, disabled honestly.
            readonly property bool canAdd: false
            readonly property bool canRemove: false
            readonly property bool usable: canAdd || canRemove

            width: Look.volumeWidth
            height: Look.toolbar

            Capsule {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Look.controlY
                width: Look.volumeWidth
                Item {
                    id: addVolBtn
                    width: (Look.volumeWidth - 1) / 2
                    height: Look.control
                    activeFocusOnTab: volumeTool.canAdd
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Add Volume")
                    Keys.onSpacePressed: (event) => { if (volumeTool.canAdd && toolbar.window.addVolume) { toolbar.window.addVolume(); event.accepted = true; } }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (volumeTool.canAdd && toolbar.window.addVolume) { toolbar.window.addVolume(); event.accepted = true; } }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (volumeTool.canAdd && toolbar.window.addVolume) { toolbar.window.addVolume(); event.accepted = true; } }
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 4
                        height: 30
                        radius: 15
                        color: Look.pressed
                        visible: addArea.pressed && volumeTool.canAdd
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 4
                        height: 30
                        radius: 15
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent.bg
                        visible: addVolBtn.activeFocus && volumeTool.canAdd
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: "plus"
                        size: 21
                        color: volumeTool.canAdd
                            ? (volumeTool.front ? Look.glyph : Look.glyphInactive)
                            : (volumeTool.front ? Look.glyphOff : Look.glyphOffInactive)
                    }
                    MouseArea {
                        id: addArea
                        anchors.fill: parent
                        enabled: volumeTool.canAdd
                        onClicked: if (toolbar.window.addVolume) toolbar.window.addVolume()
                    }
                }
                Item {
                    width: 1
                    height: Look.control
                    Rectangle {
                        anchors.centerIn: parent
                        width: 1
                        height: 20
                        color: Look.capsuleDivider
                    }
                }
                Item {
                    id: remVolBtn
                    width: (Look.volumeWidth - 1) / 2
                    height: Look.control
                    activeFocusOnTab: volumeTool.canRemove
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Delete Volume")
                    Keys.onSpacePressed: (event) => { if (volumeTool.canRemove && toolbar.window.removeVolume) { toolbar.window.removeVolume(); event.accepted = true; } }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (volumeTool.canRemove && toolbar.window.removeVolume) { toolbar.window.removeVolume(); event.accepted = true; } }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (volumeTool.canRemove && toolbar.window.removeVolume) { toolbar.window.removeVolume(); event.accepted = true; } }
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 4
                        height: 30
                        radius: 15
                        color: Look.pressed
                        visible: removeArea.pressed && volumeTool.canRemove
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 4
                        height: 30
                        radius: 15
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent.bg
                        visible: remVolBtn.activeFocus && volumeTool.canRemove
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: "minus"
                        size: 21
                        color: volumeTool.canRemove
                            ? (volumeTool.front ? Look.glyph : Look.glyphInactive)
                            : (volumeTool.front ? Look.glyphOff : Look.glyphOffInactive)
                    }
                    MouseArea {
                        id: removeArea
                        anchors.fill: parent
                        enabled: volumeTool.canRemove
                        onClicked: if (toolbar.window.removeVolume) toolbar.window.removeVolume()
                    }
                }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Look.labelY - height / 2
                text: qsTr("Volume")
                font.pixelSize: 11
                font.weight: 400
                color: volumeTool.usable
                    ? (volumeTool.front ? Look.toolLabel : Look.toolLabelInactive)
                    : (volumeTool.front ? Look.toolLabelOff : Look.toolLabelOffInactive)
            }
        }
        Tool {
            glyph: "firstAid"
            name: qsTr("First Aid")
            glyphSize: 22
            slotWidth: 70
            usable: toolbar.window.may.firstAid
            onClicked: toolbar.window.askFirstAid()
        }
        Tool {
            glyph: "partition"
            name: qsTr("Partition")
            slotWidth: 54
            usable: !!(toolbar.window.may && (toolbar.window.may.partition !== undefined ? toolbar.window.may.partition : toolbar.window.may.erase))
            onClicked: if (toolbar.window.askPartition) toolbar.window.askPartition()
        }
        Tool {
            glyph: "erase"
            name: qsTr("Erase")
            glyphSize: 22
            slotWidth: 56
            usable: toolbar.window.may.erase
            onClicked: toolbar.window.askErase()
        }
        Tool {
            glyph: "restore"
            name: qsTr("Restore")
            glyphSize: 21
            slotWidth: 50
            usable: !!(toolbar.window.may && (toolbar.window.may.restore !== undefined ? toolbar.window.may.restore : toolbar.window.may.erase))
            onClicked: if (toolbar.window.askRestore) toolbar.window.askRestore()
        }
        Tool {
            glyph: toolbar.window.may.mountLabel === "Mount" ? "mount" : "unmount"
            name: qsTr(toolbar.window.may.mountLabel)
            glyphSize: 22
            slotWidth: 78
            usable: toolbar.window.may.mount
            onClicked: toolbar.window.toggleMount()
        }
        Tool {
            glyph: "info"
            name: qsTr("Info")
            slotWidth: 36
            usable: toolbar.window.may.info
            onClicked: toolbar.window.showInfo()
        }
    }

    Platform.Menu {
        id: viewMenu
        onAboutToShow: toolbar.window.menusOpen += 1
        onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
        Platform.MenuItem { text: toolbar.window.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar"); onTriggered: toolbar.window.sidebarShown = !toolbar.window.sidebarShown }
        Platform.MenuSeparator {}
        Platform.MenuItem { text: qsTr("Show Only Volumes"); checkable: true; checked: !toolbar.window.everything; onTriggered: toolbar.window.everything = false }
        Platform.MenuItem { text: qsTr("Show All Devices"); checkable: true; checked: toolbar.window.everything; onTriggered: toolbar.window.everything = true }
    }
}

import QtQuick
import Ambrosia

// A Dock stack in macOS List view: compact Liquid Glass vertical menu of
// files and subfolders with 18pt icons, subfolder drill-down chevrons,
// keyboard navigation, drag-out support, right-click actions, and an
// "Open in Files" footer row.
Item {
    id: listPanel

    LayoutMirroring.enabled: Tr.isRtl
    LayoutMirroring.childrenInherit: true
    Accessible.role: Accessible.PopupMenu
    Accessible.name: Tr.fmt("%1 Stack", listPanel.folderName)

    // Rows of { name, path, kind, url, icon, spare }.
    property var items: []
    property bool loading: false
    property string folderName: "Downloads"
    property bool canGoBack: false
    property int selectedIndex: -1
    signal hovered(int index)
    signal opened(int index, bool revealOnly)
    signal backRequested
    signal folderOpened
    signal itemMenuRequested(int index, real gx, real gy)

    function ensureVisible(index) {
        if (index >= 0 && index < items.length)
            view.positionViewAtIndex(index, ListView.Contain);
    }

    readonly property int pad: 6
    readonly property int panelWidth: 264
    readonly property int rowHeight: 26
    readonly property int maxShown: 14
    readonly property int headerHeight: canGoBack ? 32 : 0
    readonly property int footerHeight: 33
    readonly property int listHeight: items.length > 0
        ? Math.min(items.length, maxShown) * rowHeight
        : 44

    implicitWidth: panelWidth
    implicitHeight: pad + headerHeight + listHeight + footerHeight + pad

    Glass {
        anchors.fill: parent
        material: "regular"
        radius: 16
        tint: Theme.dark ? Qt.rgba(0.12, 0.12, 0.14, 0.64) : Qt.rgba(0.98, 0.98, 0.99, 0.74)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(1, 1, 1, 0.86)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Absorb clicks between rows so the Overlay doesn't dismiss the stack.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // Subfolder breadcrumb header when drilled into a folder inside the List Stack.
    Item {
        visible: listPanel.canGoBack
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: listPanel.pad
        anchors.rightMargin: listPanel.pad
        y: listPanel.pad
        height: 28

        Rectangle {
            id: backBtn
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 22
            radius: 6
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Back")
            color: backArea.pressed ? Theme.color.fill.primary : backArea.containsMouse ? Theme.color.fill.secondary : "transparent"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28)
            Icon {
                anchors.centerIn: parent
                name: "right"
                rotation: Tr.isRtl ? 0 : 180
                size: 12
                color: Theme.color.label.primary
            }
            MouseArea {
                id: backArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: listPanel.backRequested()
            }
        }
        Label {
            anchors.centerIn: parent
            width: parent.width - 56
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: listPanel.folderName
            style: Theme.text.headline
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 0.5
            color: Theme.increaseContrast
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10))
        }
    }

    ListView {
        id: view
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: listPanel.pad
        anchors.rightMargin: listPanel.pad
        y: listPanel.pad + listPanel.headerHeight
        height: listPanel.listHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: listPanel.items

        delegate: Item {
            id: row

            required property int index
            required property var modelData

            width: view.width
            height: listPanel.rowHeight
            Accessible.role: Accessible.MenuItem
            Accessible.name: String(row.modelData.name ?? "")

            readonly property bool selected: listPanel.selectedIndex === row.index
            readonly property bool active: selected || area.containsMouse
            readonly property bool isDir: String(row.modelData.kind || "") === "inode/directory"

            Rectangle {
                anchors.fill: parent
                radius: 7
                color: row.active ? Theme.accent.bg : "transparent"
                border.width: Theme.increaseContrast && row.active ? 1 : 0
                border.color: Theme.accent.fg
            }

            Image {
                id: art
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 8
                width: 18
                height: 18
                source: row.modelData.icon
                sourceSize: Qt.size(36, 36)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                onStatusChanged: if (status === Image.Error && row.modelData.spare) source = row.modelData.spare
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 32
                anchors.right: parent.right
                anchors.rightMargin: row.isDir ? 22 : 10
                elide: Text.ElideMiddle
                text: row.modelData.name
                style: Theme.text.body
                color: row.active ? "#ffffff" : Theme.color.label.primary
            }

            Icon {
                visible: row.isDir
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 7
                name: "right"
                rotation: Tr.isRtl ? 180 : 0
                size: 11
                color: row.active ? "#ffffff" : Theme.color.label.tertiary
            }

            // Drag straight out of the Dock list stack into any app window.
            Item {
                id: dragCarrier
                Drag.active: area.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.MoveAction | Qt.CopyAction
                Drag.mimeData: ({ "text/uri-list": row.modelData.url || "" })
                Drag.hotSpot.x: 16
                Drag.hotSpot.y: row.height / 2
                Drag.onDragFinished: { x = 0; y = 0; }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                drag.target: (pressedButtons & Qt.LeftButton) ? dragCarrier : null
                onEntered: listPanel.hovered(row.index)
                onPressed: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        row.grabToImage(res => dragCarrier.Drag.imageSource = res.url);
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        const pt = row.mapToItem(null, mouse.x, mouse.y);
                        listPanel.itemMenuRequested(row.index, pt.x, pt.y - Settings.menuBarHeight);
                        return;
                    }
                    listPanel.opened(row.index, !!(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)));
                }
            }
        }
    }

    Label {
        anchors.centerIn: view
        visible: listPanel.items.length === 0 && !listPanel.loading
        text: Tr.t("No Items")
        color: Theme.color.label.secondary
    }

    // Divider + "Open in Files" footer row.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: listPanel.pad + 6
        anchors.rightMargin: listPanel.pad + 6
        y: view.y + view.height + 3
        height: 0.5
        color: Theme.increaseContrast
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10))
    }

    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: listPanel.pad
        anchors.rightMargin: listPanel.pad
        y: view.y + view.height + 7
        height: listPanel.rowHeight
        Accessible.role: Accessible.MenuItem
        Accessible.name: Tr.t("Open in Files")

        Rectangle {
            anchors.fill: parent
            radius: 7
            color: openFooterArea.containsMouse ? Theme.accent.bg : "transparent"
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 9
            name: "folder"
            size: 14
            color: openFooterArea.containsMouse ? "#ffffff" : Theme.color.label.secondary
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.right: parent.right
            anchors.rightMargin: 10
            elide: Text.ElideRight
            text: Tr.t("Open in Files")
            style: Theme.text.body
            color: openFooterArea.containsMouse ? "#ffffff" : Theme.color.label.primary
        }

        MouseArea {
            id: openFooterArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: listPanel.folderOpened()
        }
    }
}

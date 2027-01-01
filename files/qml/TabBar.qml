import QtQuick
import QtQuick.Shapes
import Ambrosia
import Files

// The window's tabs, as Finder's (File ▸ New Tab, ⌘T), measured from macOS
// 27's window tab bar in Dark (2026-11-28, on windows of a program of our
// own, behind everything): a strip 36 tall under the toolbar, in it one
// capsule 28 tall from 8 in holding every tab at an equal share, the tab
// in front a piece of it 24 tall, 2 in, a shade nearer the window's
// ground; hairlines between tabs that aren't in front; names in 11,
// centered; a disc 28 across at the right end with a plus, for a new tab.
// The pointer over a tab brings a close button to its left end. A tab is
// dragged along the bar to another place, or off it: let go over another
// window's toolbar or tab bar it becomes a tab there, anywhere else a
// window of its own (the system's drag and drop carries it, as text: see
// FinderWindow.tabAsText). A file held over a tab brings that tab forward,
// and dropped on it goes to its folder.
Item {
    id: bar

    required property var finder
    readonly property var names: finder.tabNames
    readonly property int count: names.length
    readonly property int front: finder.tabAt
    readonly property bool lit: finder.looksActive

    height: Finder.tabStrip
    Accessible.role: Accessible.PageTabList
    Accessible.name: count === 1 ? qsTr("Tab bar, 1 tab") : qsTr("Tab bar, %1 tabs").arg(count)

    // The strip's ground, and the piece above it under the toolbar: the
    // view starts lower, and what scrolls under its top must not show here.
    Rectangle {
        y: -16
        width: parent.width
        height: parent.height + 16
        color: Finder.tabBarGround
    }

    Rectangle {
        id: trough
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.right: plusBtn.left
        anchors.rightMargin: 4
        height: 28
        radius: 14
        color: Finder.tabTrough
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24))
            : Finder.tabRim
        readonly property real share: Math.max(1, (width - 4) / Math.max(1, bar.count))

        function logicalX(x) {
            return bar.LayoutMirroring.enabled ? (width - x) : x;
        }
        function tabAt(x) {
            if (bar.count <= 0) return -1;
            return Math.max(0, Math.min(bar.count - 1, Math.floor((logicalX(x) - 2) / share)));
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 2 + bar.front * trough.share
            y: 2
            width: trough.share
            height: 24
            radius: 12
            color: Finder.tabFront
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: (Theme.increaseContrast || Theme.showBorders)
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
                : Finder.tabFrontRim
        }
        Repeater {
            model: bar.count
            Item {
                id: tab
                required property int index
                readonly property bool front: index === bar.front
                readonly property bool under: area.over === index
                anchors.left: parent.left
                anchors.leftMargin: 2 + index * trough.share
                y: 2
                width: trough.share
                height: 24
                Accessible.role: Accessible.PageTab
                Accessible.name: bar.names[index] ?? ""
                Accessible.selected: front

                // A hairline before it, unless it or the one before is in
                // front.
                Rectangle {
                    visible: tab.index > 0 && !tab.front && tab.index - 1 !== bar.front
                    anchors.left: parent.left
                    anchors.leftMargin: -0.5
                    y: 4
                    width: 1
                    height: 16
                    color: Finder.tabRule
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 26
                    anchors.right: parent.right
                    anchors.rightMargin: 26
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: bar.names[tab.index] ?? ""
                    font.pixelSize: 11
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.weight: tab.front ? Font.DemiBold : Font.Medium
                    color: !bar.lit ? Theme.color.label.tertiary
                         : tab.front ? Finder.tabFrontInk
                         : Finder.tabInactiveInk
                }
                // Close, while the pointer is over the tab.
                Item {
                    visible: tab.under && !area.dragged
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    y: 3
                    width: 18
                    height: 18
                    Rectangle {
                        anchors.fill: parent
                        radius: 9
                        visible: area.overClose
                        color: Theme.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.1)
                    }
                    Shape {
                        anchors.centerIn: parent
                        width: 8
                        height: 8
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: Theme.color.label.secondary
                            strokeWidth: 1.4
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            PathSvg { path: "M0.800 0.800L7.200 7.200M7.200 0.800L0.800 7.200" }
                        }
                    }
                }
            }
        }

        // One pair of hands for every tab: the tabs are drawn anew when
        // their number changes, and a press that began on one must live
        // through that.
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            // A drag along the bar is the tab's, not the window's (which
            // moves by a drag anywhere on its top otherwise).
            preventStealing: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            property int over: -1
            property bool overClose: false
            property int held: -1
            property real from: 0
            property bool dragged: false
            property bool closing: false

            function look(x, y) {
                over = containsMouse ? trough.tabAt(x) : -1;
                const within = trough.logicalX(x) - 2 - over * trough.share;
                overClose = over >= 0 && within >= 4 && within <= 22 && y >= 5 && y <= 23;
            }
            onEntered: look(mouseX, mouseY)
            onExited: {
                over = -1;
                overClose = false;
            }
            onPressed: (mouse) => {
                look(mouse.x, mouse.y);
                if (over < 0) return;
                if (mouse.button === Qt.RightButton) {
                    const at = mapToItem(null, mouse.x, mouse.y);
                    bar.finder.tabMenu(over, at.x, at.y);
                    return;
                }
                if (mouse.button === Qt.MiddleButton) {
                    bar.finder.closeTab(over);
                    return;
                }
                held = over;
                from = mouse.x;
                dragged = false;
                closing = overClose;
                if (!closing)
                    bar.finder.showTab(held);
            }
            onPositionChanged: (mouse) => {
                if (held < 0 || closing || !(mouse.buttons & Qt.LeftButton)) {
                    look(mouse.x, mouse.y);
                    return;
                }
                // Pulled off the bar: the system's drag takes it from here.
                if (bar.count > 1 && (mouse.y < -24 || mouse.y > trough.height + 24)) {
                    const at = held;
                    held = -1;
                    dragged = false;
                    Qt.callLater(() => carrier.carry(at));
                    return;
                }
                if (Math.abs(mouse.x - from) > 8)
                    dragged = true;
                if (!dragged)
                    return;
                const to = trough.tabAt(mouse.x);
                if (to !== held) {
                    bar.finder.moveTab(held, to);
                    held = to;
                }
            }
            onReleased: (mouse) => {
                if (mouse.button !== Qt.LeftButton)
                    return;
                look(mouse.x, mouse.y);
                if (closing && overClose && over === held)
                    bar.finder.closeTab(held);
                held = -1;
                dragged = false;
                closing = false;
            }
        }

        // A tab on its way to another window, or to one of its own.
        Rectangle {
            id: carrier

            property int at: -1
            property string text: ""
            readonly property var finder: bar.finder

            function carry(tab) {
                if (at >= 0 || tab < 0 || tab >= bar.count)
                    return;
                at = tab;
                text = bar.finder.tabAsText(tab);
                name.text = bar.names[tab];
                // Its picture under the pointer: the tab as the bar draws it.
                grabToImage(result => {
                    if (!result || carrier.at < 0) return;
                    Drag.imageSource = result.url;
                    Drag.active = true;
                });
            }

            // Behind the trough, where only the grab sees it.
            z: -1
            width: Math.min(180, Math.max(90, trough.share))
            height: 24
            radius: 12
            color: Finder.tabFront
            border.width: 0.5
            border.color: Finder.tabRim

            Label {
                id: name
                anchors.centerIn: parent
                width: parent.width - 24
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                style: Theme.text.caption
                color: Theme.color.label.primary
            }

            Drag.dragType: Drag.Automatic
            Drag.supportedActions: Qt.MoveAction | Qt.CopyAction
            Drag.proposedAction: Qt.MoveAction
            Drag.hotSpot: Qt.point(width / 2, height / 2)
            Drag.mimeData: ({ "application/x-ambrosia-files-tab": text })
            // Moved: another window has it. Copied: let go over this
            // window's own bar, where it stays. Otherwise nothing took
            // it, and it gets a window.
            Drag.onDragFinished: (action) => {
                const tab = at;
                at = -1;
                Drag.active = false;
                if (tab < 0 || tab >= bar.count)
                    return;
                if (action === Qt.MoveAction)
                    bar.finder.closeTab(tab);
                else if (action !== Qt.CopyAction)
                    bar.finder.tabToWindow(tab);
            }
        }

        // A drag of files: held over a tab it comes forward; dropped, they
        // go to its folder.
        DropArea {
            id: drops
            anchors.fill: parent
            keys: ["text/uri-list"]
            property int over: -1
            onEntered: (drag) => {
                drag.accept(Qt.MoveAction);
                bar.finder.springOver("");
                over = trough.tabAt(drag.x);
                forward.restart();
            }
            onPositionChanged: (drag) => {
                const at = trough.tabAt(drag.x);
                if (at !== over) {
                    over = at;
                    forward.restart();
                }
            }
            onExited: {
                forward.stop();
                over = -1;
                bar.finder.springLeft();
            }
            onDropped: (drop) => {
                forward.stop();
                const to = over;
                over = -1;
                const targetUrl = to >= 0 ? bar.finder.tabUrl(to) : "";
                drop.accept(to >= 0 && targetUrl.toString() !== "" ? bar.finder.dropOn(drop.urls, targetUrl, drop.supportedActions) : Qt.IgnoreAction);
            }
        }
        Timer {
            id: forward
            interval: 700
            onTriggered: if (drops.over >= 0) bar.finder.showTab(drops.over)
        }
    }

    Rectangle {
        id: plusBtn
        anchors.right: parent.right
        anchors.rightMargin: 8
        width: 28
        height: 28
        radius: 14
        color: Finder.tabPlusFill
        border.width: plusDrop.containsDrag ? 2 : ((Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5)
        border.color: plusDrop.containsDrag ? Theme.accent.bg
            : (Theme.increaseContrast || Theme.showBorders)
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.26))
                : Finder.tabPlusRim
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("New Tab")
        Keys.onSpacePressed: (event) => { bar.finder.newTab(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } bar.finder.newTab(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } bar.finder.newTab(); event.accepted = true; }
        Rectangle {
            visible: plusBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -2
            radius: 16
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Rectangle {
            anchors.fill: parent
            radius: 14
            visible: plus.pressed
            color: Theme.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)
        }
        Shape {
            anchors.centerIn: parent
            width: 10
            height: 10
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: bar.lit ? (Theme.dark ? "#ffffff" : "#000000") : Theme.color.label.tertiary
                strokeWidth: 1.4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M5 0.500V9.500M0.500 5H9.500" }
            }
        }
        DropArea {
            id: plusDrop
            anchors.fill: parent
            keys: ["text/uri-list"]
            onEntered: (drag) => {
                if (drag.urls && drag.urls.some(u => u.toString().startsWith("file://")))
                    drag.accept(Qt.CopyAction);
            }
            onDropped: (drop) => {
                const local = Array.from(drop.urls ?? []).find(u => u.toString().startsWith("file://"));
                if (local) {
                    bar.finder.newTab(local);
                    drop.accept(Qt.CopyAction);
                }
            }
        }
        MouseArea {
            id: plus
            anchors.fill: parent
            onClicked: bar.finder.newTab()
        }
    }
}

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import Settings
import org.ambrosia.glass

// The flush Liquid Glass sidebar (macOS 27.2.1 System Settings): full-height
// translucent glass pane along the window's left edge with a crisp 1px hairline
// divider, holding the traffic lights, the search pill and the pane groups.
Item {
    id: sidebar

    required property var settings
    readonly property alias search: search
    // Positions inside the panel, from the window's.
    readonly property int inset: Look.sidebarInset
    readonly property bool flush: inset === 0

    // Glass where the compositor has our effect (org.ambrosia.glass), and
    // see-through only in the window in front, as a Mac's sidebar is: the
    // window leaves a hole under it then (Backing.qml). Solid otherwise.
    readonly property bool glassy: pane.available
    readonly property bool clear: glassy && !Theme.reduceTransparency && sidebar.settings.looksActive
    readonly property int room: 24
    property color fillTint: clear ? Look.sidebarGlass : Look.sidebar

    Behavior on fillTint {
        ColorAnimation { duration: Theme.reduceMotion ? 0 : 120 }
    }

    // Floating-mode shadow (unused when flush).
    Item {
        id: cast
        visible: !sidebar.flush
        anchors.fill: parent
        anchors.margins: -sidebar.room
        layer.enabled: !sidebar.flush
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: outline
        }

        Rectangle {
            x: sidebar.room
            y: sidebar.room
            width: sidebar.width
            height: sidebar.height
            radius: Look.sidebarRadius
            color: Look.sidebar
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: Theme.dark ? 0.4 : 0.09
                shadowBlur: 0.5
                shadowVerticalOffset: 1
                blurMax: 24
            }
        }
    }

    Item {
        id: outline
        anchors.fill: cast
        visible: false
        layer.enabled: !sidebar.flush

        Rectangle {
            x: sidebar.room
            y: sidebar.room
            width: sidebar.width
            height: sidebar.height
            radius: Look.sidebarRadius
        }
    }

    // When flush, extend the GlassPane by windowRadius to the right under the
    // opaque content Backing so the visible glass has rounded left corners and
    // a razor-sharp vertical right edge along the hairline divider.
    GlassPane {
        id: pane
        x: 0
        y: 0
        width: sidebar.flush ? sidebar.width + Look.windowRadius : sidebar.width
        height: sidebar.height
        radius: sidebar.flush ? Look.windowRadius : Look.sidebarRadius
        material: "regular"
        visible: !Theme.reduceTransparency && sidebar.fillTint.a < 1
    }

    // Flush sidebar fill: rounded on the left corners, square on the right.
    Shape {
        visible: sidebar.flush
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: sidebar.fillTint
            PathSvg {
                readonly property real r: Look.windowRadius
                readonly property real w: sidebar.width
                readonly property real h: sidebar.height
                path: w < 4 || h < 4 ? ""
                    : `M${r} 0H${w}V${h}H${r}A${r} ${r} 0 0 1 0 ${h - r}V${r}A${r} ${r} 0 0 1 ${r} 0Z`
            }
        }
    }
    Rectangle {
        visible: sidebar.flush
        anchors.right: parent.right
        width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        height: parent.height
        color: Look.sidebarRim
    }

    // Floating sidebar fill (unused when flush).
    Rectangle {
        id: panel
        visible: !sidebar.flush
        anchors.fill: parent
        radius: Look.sidebarRadius
        color: sidebar.fillTint
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: Look.sidebarRim
    }

    TrafficLights {
        x: Look.lightsX - sidebar.inset
        y: Look.lightsY - sidebar.inset
        window: sidebar.settings
        closable: !sidebar.settings.underSheet
    }

    function stepSearch(delta) {
        const flat = [];
        const groupsList = Panes.listed(search.text);
        for (let g = 0; g < groupsList.length; g++) {
            for (let i = 0; i < groupsList[g].length; i++)
                flat.push(groupsList[g][i]);
        }
        if (flat.length === 0) return;
        const idx = flat.findIndex(p => p.id === sidebar.settings.sidebarPane);
        const next = idx < 0
            ? (delta >= 0 ? 0 : flat.length - 1)
            : (idx + delta + flat.length) % flat.length;
        sidebar.settings.choose(flat[next].id);
    }

    function revealPane(paneId) {
        if (list.height <= 0 || !paneId) return;
        if (paneId === "appleaccount" && appleCard.visible) {
            if (appleCard.y < list.contentY) list.contentY = 0;
            return;
        }
        for (let g = 0; g < groupRepeater.count; g++) {
            const grp = groupRepeater.itemAt(g);
            if (!grp) continue;
            for (let i = 0; i < grp.rowRepeater.count; i++) {
                const r = grp.rowRepeater.itemAt(i);
                if (!r || r.modelData.id !== paneId) continue;
                const top = grp.y + r.y;
                const bottom = top + r.height;
                if (top < list.contentY)
                    list.contentY = Math.max(0, top - 8);
                else if (bottom > list.contentY + list.height)
                    list.contentY = Math.min(Math.max(0, list.contentHeight - list.height), bottom - list.height + 10);
                return;
            }
        }
    }

    Connections {
        target: sidebar.settings
        function onSidebarPaneChanged() {
            Qt.callLater(() => sidebar.revealPane(sidebar.settings.sidebarPane));
        }
    }

    SearchField {
        id: search
        x: Look.searchX - sidebar.inset
        y: Look.searchY - sidebar.inset
        enabled: !sidebar.settings.underSheet
        opacity: enabled ? 1 : Look.sheetFadeIcon
        onAccepted: {
            const first = Panes.listed(text)[0]?.[0];
            if (first)
                sidebar.settings.choose(first.id);
        }
        onStepped: delta => sidebar.stepSearch(delta)
    }

    Flickable {
        id: list
        y: Look.listTop - sidebar.inset
        width: parent.width
        height: parent.height - y
        contentHeight: groups.implicitHeight + 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.List
        Accessible.name: "Settings categories"

        Column {
            id: groups
            width: parent.width
            spacing: Look.groupGap

            // macOS 26 top-of-sidebar Apple Account profile card
            Item {
                id: appleCard
                visible: search.text.trim() === ""
                readonly property bool current: sidebar.settings.sidebarPane === "appleaccount"
                readonly property bool lit: current && sidebar.settings.looksActive && !sidebar.settings.underSheet
                width: groups.width
                height: 52
                activeFocusOnTab: visible && !sidebar.settings.underSheet
                Accessible.role: Accessible.ListItem
                Accessible.name: AppleAccount.signedIn ? (AppleAccount.displayName || AppleAccount.appleId) : qsTr("Sign in to Apple Account")
                Keys.onPressed: (event) => {
                    if (!sidebar.settings.underSheet && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                        sidebar.settings.choose("appleaccount");
                        event.accepted = true;
                    }
                }
                Rectangle {
                    visible: appleCard.activeFocus && appleCard.focusReason === Qt.TabFocusReason
                    x: Look.rowX - sidebar.inset
                    width: Look.rowWidth
                    height: parent.height
                    radius: 10
                    color: "transparent"
                    border.width: 2
                    border.color: Look.focusRing
                }

                Rectangle {
                    x: Look.rowX - sidebar.inset
                    width: Look.rowWidth
                    height: parent.height
                    radius: 10
                    visible: appleCard.current
                    color: appleCard.lit ? Look.sidebarSelected : sidebar.settings.underSheet ? Look.selectionUnderSheet : Look.selectionInactive
                }

                Rectangle {
                    id: avatarCircle
                    x: Look.rowX - sidebar.inset + 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40
                    radius: 20
                    border.width: appleCard.lit ? 1.5 : 0
                    border.color: Qt.rgba(1, 1, 1, 0.72)
                    opacity: sidebar.settings.underSheet ? Look.sheetFadeIcon : 1
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: AppleAccount.signedIn ? "#5aa9ff" : (Look.dark ? "#54555a" : "#c7c9cf") }
                        GradientStop { position: 1.0; color: AppleAccount.signedIn ? "#0a60ff" : (Look.dark ? "#3b3c40" : "#a3a6ae") }
                    }
                    Text {
                        visible: AppleAccount.signedIn
                        anchors.centerIn: parent
                        textFormat: Text.PlainText
                        text: AppleAccount.initials || "A"
                        font.family: Theme.uiFont
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }
                    Glyph {
                        visible: !AppleAccount.signedIn
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        name: "person"
                        size: 28
                        color: "#ffffff"
                    }
                }

                Column {
                    x: avatarCircle.x + avatarCircle.width + 10
                    width: Look.rowX - sidebar.inset + Look.rowWidth - x - 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    opacity: sidebar.settings.underSheet ? Look.sheetFade : 1

                    Label {
                        width: parent.width
                        text: AppleAccount.signedIn ? (AppleAccount.displayName || AppleAccount.appleId) : qsTr("Sign in")
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        color: appleCard.lit ? Theme.accent.fg : Theme.color.label.primary
                    }
                    Label {
                        width: parent.width
                        text: AppleAccount.signedIn ? qsTr("Apple Account") : qsTr("iCloud, Mail & more")
                        style: Theme.text.caption
                        elide: Text.ElideRight
                        color: appleCard.lit ? Qt.rgba(1, 1, 1, 0.85) : Theme.color.label.secondary
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !sidebar.settings.underSheet
                    onClicked: sidebar.settings.choose("appleaccount")
                }
            }

            Repeater {
                id: groupRepeater
                model: Panes.listed(search.text)
                Column {
                    id: group
                    required property var modelData
                    readonly property alias rowRepeater: rowsRep
                    width: groups.width

                    Repeater {
                        id: rowsRep
                        model: group.modelData
                        Item {
                            id: row
                            required property var modelData
                            readonly property bool current: sidebar.settings.sidebarPane === modelData.id
                            readonly property bool lit: current && sidebar.settings.looksActive && !sidebar.settings.underSheet
                            width: group.width
                            height: Look.row
                            activeFocusOnTab: !sidebar.settings.underSheet
                            Accessible.role: Accessible.ListItem
                            Accessible.name: row.modelData.name
                            Keys.onPressed: (event) => {
                                if (!sidebar.settings.underSheet && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                                    sidebar.settings.choose(row.modelData.id);
                                    event.accepted = true;
                                }
                            }
                            Rectangle {
                                visible: row.activeFocus && row.focusReason === Qt.TabFocusReason
                                x: Look.rowX - sidebar.inset
                                width: Look.rowWidth
                                height: parent.height
                                radius: Look.rowRadius
                                color: "transparent"
                                border.width: 2
                                border.color: Look.focusRing
                            }

                            Rectangle {
                                x: Look.rowX - sidebar.inset
                                width: Look.rowWidth
                                height: parent.height
                                radius: Look.rowRadius
                                visible: row.current
                                color: row.lit ? Look.sidebarSelected : sidebar.settings.underSheet ? Look.selectionUnderSheet : Look.selectionInactive
                            }
                            PaneIcon {
                                x: Look.rowIconX - sidebar.inset
                                opacity: sidebar.settings.underSheet ? Look.sheetFadeIcon : 1
                                anchors.verticalCenter: parent.verticalCenter
                                glyph: row.modelData.glyph
                                tint: row.modelData.tint
                            }
                            Label {
                                x: Look.rowLabelX - sidebar.inset
                                width: Look.rowX - sidebar.inset + Look.rowWidth - x - 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.name
                                font.weight: row.current ? Font.DemiBold : Font.Medium
                                elide: Text.ElideRight
                                opacity: sidebar.settings.underSheet ? Look.sheetFade : 1
                                color: row.lit ? Theme.accent.fg : Theme.color.label.primary
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !sidebar.settings.underSheet
                                onClicked: sidebar.settings.choose(row.modelData.id)
                            }
                        }
                    }
                }
            }
        }
    }
}

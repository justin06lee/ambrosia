import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import Settings

// A sheet over the window, as System Settings shows them (Bluetooth's ⓘ,
// Wi-Fi's Details…): the window dimmed under it, the sheet centred on it
// with 24 corners, a dark outline and a lighter rim inside; its boxes 20
// in, and its buttons along the foot under a rule, the default one on the
// right. Escape closes it, Return presses the default button. One with a
// sidebar of its own (Wi-Fi's Details…) has it inset 8 on the left, pageX
// wide with the inset, and its page scrolling in bodyHeight over the
// buttons. One taller than the window allows hangs from the toolbar's foot,
// its page scrolling.
Item {
    id: sheet

    // The window it covers (a page's settings).
    required property var settings
    property bool open: false
    property bool chromeless: false
    property bool closeOnEscape: true
    property bool acceptOnReturn: true
    property real sheetWidth: 490
    property real margin: chromeless ? 0 : Look.margin
    property real pageX: 0
    property real bodyHeight: 0
    // Room under the last box (24 under Wi-Fi's Other… form).
    property real below: chromeless ? 0 : Look.margin
    property alias side: sideArea.data
    default property alias content: column.data
    // Buttons on the left of the foot, and on the right (the default last).
    property alias leading: leadingRow.data
    property alias trailing: trailingRow.data
    signal accepted()

    // On top of any other sheet open (Advanced…'s Network Settings…): one
    // under another draws inactive and takes nothing.
    readonly property bool onTop: settings.topSheet === sheet

    function close() { open = false; }
    onOpenChanged: settings.sheets = open ? settings.sheets.concat([sheet]) : settings.sheets.filter(s => s !== sheet)
    Component.onDestruction: if (open) settings.sheets = settings.sheets.filter(s => s !== sheet)

    parent: settings.contentItem
    anchors.fill: parent
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    z: 100 + Math.max(0, settings.sheets.indexOf(sheet))
    visible: opacity > 0
    opacity: open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.fast } }

    // Escape puts back a field being typed in (a NameField's revert) and
    // closes; Return keeps what's typed, then presses the default button.
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: (sheet.open && sheet.onTop && sheet.closeOnEscape) && !(Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)
        onActivated: {
            const field = sheet.settings.activeFocusItem;
            if (field && typeof field.revert === "function")
                field.revert();
            sheet.close();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: sheet.open && sheet.onTop && sheet.acceptOnReturn
        onActivated: {
            panel.forceActiveFocus();
            sheet.accepted();
        }
    }

    // The window dimmed round the sidebar, which floats above it faded
    // (Sidebar.qml); the window under it takes no clicks while it's up.
    Shape {
        anchors.fill: parent
        opacity: Theme.dark ? 0.3 : 0.12
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "black"
            strokeWidth: -1
            fillRule: ShapePath.OddEvenFill
            PathRectangle { width: sheet.width; height: sheet.height; radius: Look.windowRadius }
            PathRectangle {
                x: Theme.isRtl ? (sheet.width - Look.sidebarInset - Look.sidebarWidth) : Look.sidebarInset
                y: Look.sidebarInset
                width: Look.sidebarWidth
                height: sheet.height - 2 * Look.sidebarInset
                radius: Look.sidebarRadius
            }
        }
    }
    MouseArea {
        anchors.left: parent.left
        anchors.leftMargin: Look.sidebarInset + Look.sidebarWidth
        anchors.right: parent.right
        height: parent.height
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: panel
        enabled: sheet.onTop
        clip: sheet.chromeless
        readonly property real foot: sheet.chromeless ? 0 : (1 + 2 * Look.margin + Look.popupHeight)
        x: Math.round((parent.width - width) / 2)
        // Centred, a half point up as the Mac rounds (Other…: 209 of 209.5).
        y: Math.max(Look.toolbar, Math.floor((parent.height - height) / 2))
        width: sheet.sheetWidth
        height: body.height + foot
        radius: 24
        color: Look.sheet
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: Theme.increaseContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : Look.sheetOutline
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.6 : 0.25
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 23.5
            color: "transparent"
            border.width: 1
            border.color: Look.sheetRim
        }
        Rectangle {
            id: sideArea
            visible: sheet.pageX > 0
            anchors.left: parent.left
            anchors.leftMargin: Look.sidebarInset
            y: Look.sidebarInset
            width: sheet.pageX - Look.sidebarInset
            height: parent.height - 2 * Look.sidebarInset
            radius: parent.radius - Look.sidebarInset
            color: Look.sidebar
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
            border.color: Theme.increaseContrast
                ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                : Theme.showBorders
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                    : Look.sidebarRim
        }
        Flickable {
            id: body
            anchors.left: parent.left
            anchors.leftMargin: sheet.pageX
            anchors.right: parent.right
            height: sheet.bodyHeight > 0 ? sheet.bodyHeight
                : Math.min(contentHeight, sheet.height - Look.toolbar - Look.sheetBelow - panel.foot)
            contentHeight: column.height + sheet.margin + sheet.below
            clip: contentHeight > height
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            // Set while a trackpad moves the page (kit/scrolling.h).
            property bool scrolling: false
            Column {
                id: column
                anchors.left: parent.left
                anchors.leftMargin: sheet.margin
                y: sheet.margin
                width: body.width - 2 * sheet.margin
                spacing: Look.boxGap
            }
        }
        // The overlay scroll bar, while the page moves.
        Rectangle {
            visible: body.interactive
            anchors.right: body.right
            anchors.rightMargin: 3
            y: 3 + body.visibleArea.yPosition * (body.height - 6)
            width: 6
            height: body.visibleArea.heightRatio * (body.height - 6)
            radius: 3
            color: Theme.dark ? "#73ffffff" : "#59000000"
            opacity: body.moving || body.scrolling ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
        }
        Rectangle {
            id: rule
            visible: !sheet.chromeless
            anchors.left: parent.left
            anchors.leftMargin: sheet.pageX
            anchors.right: parent.right
            y: body.height
            height: 1
            color: Look.sheetRule
        }
        Row {
            id: leadingRow
            visible: !sheet.chromeless
            anchors.left: parent.left
            anchors.leftMargin: sheet.pageX + Look.margin
            y: rule.y + 1 + Look.margin
            spacing: 8
        }
        Row {
            id: trailingRow
            visible: !sheet.chromeless
            anchors.right: parent.right
            anchors.rightMargin: Look.margin
            y: leadingRow.y
            spacing: 8
        }
    }

    FocusTrap {
        target: panel
        active: sheet.open && sheet.onTop
    }
}

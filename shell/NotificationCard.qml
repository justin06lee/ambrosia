import Quickshell.Widgets
import QtQuick
import Ambrosia

// One notification on glass, as a banner or in the notification center: its
// app's icon on a tile (or its own picture), the app's name and when it
// came, what it says, and its actions other than the default one as buttons.
// A click runs the default; on hover a close button shows at the top left,
// as on a Mac.
// Without previews (Settings) it says only that there's one.
Item {
    id: card

    property string appName
    Accessible.role: Accessible.AlertMessage
    Accessible.name: (card.appName ? card.appName + ": " : "") + (card.showPreviews ? (card.summary || card.body) : "Notification")
    property string iconSource
    // The icon is an app's with no tile of its own: it gets a plain one.
    property bool iconPlain: false
    property string summary
    property string body
    // When it came (ms since the epoch), against `now`; 0 is "now".
    property real time: 0
    property date now: new Date()
    property var buttons: []
    property bool closable: true
    // Drawn behind a stack: no text, only the glass.
    property bool blank: false
    readonly property alias hovered: area.containsMouse
    property real swipeX: 0
    property bool swiping: false

    signal activated
    signal closeClicked
    signal closeAllClicked
    signal swipedDismiss
    signal contextRequested(real gx, real gy)

    transform: Translate {
        x: card.swipeX
        Behavior on x {
            enabled: !card.swiping
            NumberAnimation { duration: Settings.reduceMotion ? 0 : 180; easing.type: Easing.OutCubic }
        }
    }
    opacity: card.swiping ? Math.max(0.18, 1 - card.swipeX / 160) : 1.0

    readonly property bool showPreviews: Settings.notificationPreviews && Settings.notificationPreviewsMode !== "never"
    readonly property int bodyHeight: Math.max(row.implicitHeight + 2 * 12, 58)
    implicitWidth: 344
    implicitHeight: bodyHeight + (buttons.length && !blank ? actions.height + Theme.space.s3 : 0)

    function sanitizeBody(raw) {
        const s = String(raw ?? "").replace(/\0/g, "");
        if (!s) return "";
        // Allow only safe Freedesktop body-markup inline tags (<b>, <i>, <u>, <br>);
        // strip/escape everything else (blocking <img src=...>, <font>, <a href=...>, etc.).
        const tokens = [];
        const marked = s.replace(/<\/?(?:b|i|u)\s*>|<br\s*\/?>/gi, tag => {
            const idx = tokens.length;
            tokens.push(tag.toLowerCase().replace(/\s+/g, ""));
            return "\u0000" + idx + "\u0000";
        });
        const escaped = marked.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/\n/g, "<br>");
        return escaped.replace(/\u0000(\d+)\u0000/g, (_, idx) => tokens[Number(idx)] ?? "");
    }

    function ago(time, now) {
        if (!time) return "now";
        const minutes = Math.floor((now.getTime() - time) / 60000);
        if (minutes < 1) return "now";
        if (minutes < 60) return `${minutes}m ago`;
        const then = new Date(time);
        const days = Math.round((new Date(now.getFullYear(), now.getMonth(), now.getDate())
            - new Date(then.getFullYear(), then.getMonth(), then.getDate())) / 86400000);
        if (days === 0) return `${Math.floor(minutes / 60)}h ago`;
        if (days === 1) return "Yesterday";
        if (days < 7) return Qt.formatDate(then, "dddd");
        return Qt.formatDate(then, "MMM d");
    }

    Glass {
        anchors.fill: parent
        material: "clear"
        tint: Theme.dark ? Qt.rgba(1, 1, 1, 0.11) : Qt.rgba(1, 1, 1, 0.54)
        rimColor: Qt.rgba(1, 1, 1, Theme.dark ? 0.36 : 0.86)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.14)
        radius: 19
        // A blank card peeks out from under another: no shadow of its own,
        // which would fill the cut round its corners.
        shadow: card.blank ? null : Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        property real pressX: 0
        property bool moved: false
        onPressed: mouse => {
            if (mouse.button === Qt.RightButton) {
                const pt = mapToItem(null, mouse.x, mouse.y);
                card.contextRequested(pt.x, pt.y);
                return;
            }
            if (mouse.button === Qt.MiddleButton) {
                if (card.blank) return;
                if (mouse.modifiers & Qt.AltModifier) card.closeAllClicked();
                else card.closeClicked();
                return;
            }
            pressX = mouse.x;
            moved = false;
        }
        onWheel: wheel => {
            if (card.blank) return;
            const px = wheel.pixelDelta.x;
            const py = wheel.pixelDelta.y;
            const ax = wheel.angleDelta.x;
            const ay = wheel.angleDelta.y;
            if ((px >= 48 && Math.abs(px) > Math.abs(py) * 1.5)
                    || (ax <= -90 && Math.abs(ax) > Math.abs(ay) * 1.5)) {
                card.swipedDismiss();
                wheel.accepted = true;
            }
        }
        onPositionChanged: mouse => {
            if (!(mouse.buttons & Qt.LeftButton) || card.blank) return;
            const dx = mouse.x - pressX;
            if (!moved && Math.abs(dx) > 6) moved = true;
            if (moved && dx > 0) {
                card.swiping = true;
                card.swipeX = dx;
            }
        }
        onReleased: mouse => {
            if (mouse.button !== Qt.LeftButton) return;
            if (card.swiping) {
                const dismiss = card.swipeX >= 64;
                card.swiping = false;
                card.swipeX = 0;
                if (dismiss) card.swipedDismiss();
                return;
            }
            if (!moved) card.activated();
        }
        onCanceled: {
            card.swiping = false;
            card.swipeX = 0;
            moved = false;
        }
    }

    Row {
        id: row
        visible: !card.blank
        x: 14
        y: Math.round((card.bodyHeight - height) / 2)
        width: parent.width - 14 - 16
        spacing: 13

        // 32 pt visible squircle tile (scaled 256/208 for the tile canvas), vertically centered.
        Item {
            width: 32
            height: 32
            anchors.verticalCenter: parent.verticalCenter

            AppTile {
                anchors.centerIn: parent
                width: Math.round(32 * 256 / 208)
                height: width
                tiled: !card.iconPlain
                iconStyle: Settings.iconStyle
                accentColor: Theme.accent.bg
                IconImage {
                    anchors.fill: parent
                    source: card.iconSource
                }
            }
        }

        Column {
            width: row.width - 32 - row.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Item {
                width: parent.width
                height: titleLabel.implicitHeight

                Label {
                    id: titleLabel
                    width: parent.width - (timeLabel.visible ? timeLabel.implicitWidth + Theme.space.s2 : 0)
                    text: card.showPreviews ? (card.summary || card.appName) : (card.appName || "Notification")
                    style: Theme.text.headline
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.96) : Qt.rgba(0, 0, 0, 0.90)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                }
                Label {
                    id: timeLabel
                    visible: card.time > 0
                    anchors { right: parent.right; verticalCenter: titleLabel.verticalCenter }
                    text: card.ago(card.time, card.now)
                    style: Theme.text.caption
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.65) : Qt.rgba(0, 0, 0, 0.48)
                }
            }
            Label {
                width: Math.max(0, parent.width - 22)
                visible: text !== ""
                text: card.showPreviews ? card.sanitizeBody(card.body) : "Notification"
                color: Theme.dark ? Qt.rgba(1, 1, 1, 0.92) : Qt.rgba(0, 0, 0, 0.84)
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
            }
        }
    }

    Row {
        id: actions
        visible: card.buttons.length > 0 && !card.blank
        x: Theme.space.s3
        y: card.bodyHeight
        width: parent.width - 2 * Theme.space.s3
        spacing: Theme.space.s2

        Repeater {
            model: card.buttons
            Rectangle {
                id: actBtn
                required property var modelData
                width: (actions.width - (card.buttons.length - 1) * actions.spacing) / Math.max(1, card.buttons.length)
                height: 26
                radius: 13
                color: actArea.pressed
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.18))
                    : actArea.containsMouse
                        ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.13))
                        : (Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08))
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
                border.color: (Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.36))
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.72))

                Label {
                    anchors.centerIn: parent
                    text: actBtn.modelData.text
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.dark ? Qt.rgba(1, 1, 1, 0.96) : Qt.rgba(0, 0, 0, 0.88)
                }
                MouseArea {
                    id: actArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: actBtn.modelData.invoke()
                }
            }
        }
    }

    // Close: shown on hover, top left, as on a Mac.
    Rectangle {
        visible: card.closable && !card.blank && (area.containsMouse || closeArea.containsMouse)
        x: -6
        y: -6
        width: 20
        height: 20
        radius: 10
        color: closeArea.containsMouse
            ? (Theme.reduceTransparency ? (Theme.dark ? "#3e3d3c" : "#ffffff") : (Theme.dark ? Qt.rgba(0.28, 0.28, 0.30, 0.92) : Qt.rgba(1, 1, 1, 0.98)))
            : (Theme.reduceTransparency ? (Theme.dark ? "#2c2b2a" : "#ececec") : (Theme.dark ? Qt.rgba(0.18, 0.18, 0.20, 0.86) : Qt.rgba(0.96, 0.96, 0.97, 0.92)))
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(0, 0, 0, 0.14))

        Icon {
            anchors.centerIn: parent
            name: "close"
            size: 10
            weight: 2.0
            color: Theme.color.label.secondary
        }
        MouseArea {
            id: closeArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: mouse => {
                if (mouse.modifiers & Qt.AltModifier) card.closeAllClicked();
                else card.closeClicked();
            }
        }
    }
}

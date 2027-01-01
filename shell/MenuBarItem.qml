import Quickshell
import QtQuick
import Ambrosia

// One menu bar entry: a title, an icon of ours or a picture (an app's own
// status icon) on a capsule that lights on hover and while its menu is open. With a `menu` (a list of MenuView entries, a
// function returning one, or an app's QsMenuHandle) it opens that menu on
// press; without one it just emits pressed().
Item {
    id: item

    property string owner
    property string accessibleName: ""
    property var menu: null
    property string text
    property string leadingText: ""
    property string icon
    // A picture's source, for an icon that isn't one of ours.
    property string image
    readonly property bool pictured: icon !== "" || image !== ""
    property real iconSize: Theme.size.menubar.icon
    property real iconOpacity: 1
    property real textOpacity: 1
    property bool lightInk: Theme.dark
    property color inkColor: Theme.color.label.primary
    property bool bold
    property bool badge: false
    property bool analogClock: false
    property date clockDate: new Date()
    property bool active: (Popups.menuOpen && Popups.owner === owner && Popups.screen === QsWindow.window?.screen)
        || (Popups.helpPreview !== null && Popups.helpPreview.owner === owner && Popups.screen === QsWindow.window?.screen)
    property bool reorderable: false
    property real padding: (pictured || badge) ? 9.5 : Theme.size.menubar.itemPadding
    property real leftPadding: padding
    signal pressed
    signal altPressed
    signal middlePressed
    signal rightPressed
    signal wheelStepped(int delta)
    signal reordered(int delta)
    signal draggedOff

    readonly property bool largeBar: Settings.menuBarSize === "large"
    readonly property real effectiveIconSize: largeBar ? (iconSize + 2) : iconSize
    readonly property real leadRoom: (pictured && leadingText !== "") ? (leadLabel.implicitWidth + 4) : 0
    readonly property real analogSize: largeBar ? 18 : 16
    readonly property real analogRoom: analogClock ? (analogSize + (text !== "" ? (label.implicitWidth + 6) : 0)) : 0
    implicitHeight: largeBar ? 28 : 24
    implicitWidth: (analogClock ? analogRoom : badge ? 22 : pictured ? (leadRoom + effectiveIconSize) : label.implicitWidth) + leftPadding + padding
    Accessible.role: Accessible.MenuItem
    Accessible.name: item.accessibleName || item.text || item.owner

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: item.lightInk ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.11)
        opacity: item.active ? 1 : 0
        // Lights at once while a menu is open, so switching titles is crisp.
        Behavior on opacity {
            enabled: !Popups.menuOpen && !Settings.reduceMotion
            NumberAnimation { duration: Theme.fade.fast; easing.type: Easing.BezierSpline; easing.bezierCurve: [...Theme.fade.curve, 1, 1] }
        }
    }

    Label {
        visible: label.visible && item.lightInk && !Theme.dark
        x: label.x
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 1
        text: item.text
        opacity: item.textOpacity * 0.18
        style: label.style
        font.pixelSize: label.font.pixelSize
        font.weight: label.font.weight
        font.letterSpacing: label.font.letterSpacing
        font.features: ({ "tnum": 1 })
        color: "#000000"
    }

    Label {
        id: label
        visible: (!item.pictured && !item.badge && !item.analogClock) || (item.analogClock && item.text !== "")
        x: item.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0
        text: item.text
        opacity: item.textOpacity
        color: item.inkColor
        style: item.bold ? Theme.text.headline : Theme.text.body
        font.pixelSize: (item.bold ? Theme.text.headline.size : Theme.text.body.size) + (item.largeBar ? 2 : 0)
        font.weight: item.bold ? Font.Bold : Font.Medium
        // Cursive Arabic script must use 0 letterSpacing so glyphs join cleanly (Round AFB).
        font.letterSpacing: /[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]/.test(item.text) ? 0 : (item.owner === "clock" ? -0.15 : item.bold ? -0.15 : -0.32)
        font.features: ({ "tnum": 1 })
    }

    // macOS live monochrome Analog menu bar clock dial (16×16 pt).
    Rectangle {
        visible: item.analogClock
        x: item.leftPadding + (item.text !== "" ? (label.implicitWidth + 6) : 0)
        anchors.verticalCenter: parent.verticalCenter
        width: item.analogSize
        height: item.analogSize
        radius: width / 2
        color: "transparent"
        border.width: 1.4
        border.color: item.inkColor
        opacity: item.textOpacity

        // Hour hand
        Item {
            x: parent.width / 2
            y: parent.height / 2
            rotation: ((item.clockDate.getHours() % 12) + item.clockDate.getMinutes() / 60) * 30
            Rectangle {
                x: -0.75
                y: -parent.parent.height * 0.28
                width: 1.5
                height: parent.parent.height * 0.30
                radius: 0.75
                color: item.inkColor
            }
        }
        // Minute hand
        Item {
            x: parent.width / 2
            y: parent.height / 2
            rotation: item.clockDate.getMinutes() * 6
            Rectangle {
                x: -0.6
                y: -parent.parent.height * 0.37
                width: 1.2
                height: parent.parent.height * 0.39
                radius: 0.6
                color: item.inkColor
            }
        }
        // Center dot
        Rectangle {
            anchors.centerIn: parent
            width: 2
            height: 2
            radius: 1
            color: item.inkColor
        }
    }

    Label {
        id: leadLabel
        visible: item.pictured && item.leadingText !== ""
        x: item.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -0.5
        text: item.leadingText
        opacity: item.iconOpacity
        color: item.inkColor
        style: Theme.text.caption
        font.pixelSize: item.largeBar ? 14 : 12
        font.weight: Font.Medium
        font.features: ({ "tnum": 1 })
    }

    // macOS 26 Input Source solid rounded badge with inverted cut-out glyph (22x15.5pt, r=3.5).
    Rectangle {
        visible: item.badge
        anchors.centerIn: parent
        width: 22
        height: 15.5
        radius: 3.5
        color: item.inkColor

        Text {
            anchors.centerIn: parent
            text: item.text
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: item.text.length <= 1 ? 12 : 10
            font.weight: Font.DemiBold
            color: item.lightInk ? "#1e1e1e" : "#ffffff"
        }
    }

    Icon {
        visible: !!item.icon && item.lightInk && !Theme.dark
        x: item.leftPadding + item.leadRoom
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 0.5
        name: item.icon
        size: item.effectiveIconSize
        color: "#000000"
        opacity: item.iconOpacity * 0.16
    }

    Icon {
        visible: !!item.icon
        x: item.leftPadding + item.leadRoom
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -0.5
        name: item.icon
        size: item.effectiveIconSize
        color: item.inkColor
        opacity: item.iconOpacity
    }

    StatusIcon {
        visible: item.image !== ""
        x: item.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        source: item.image
        size: item.effectiveIconSize
        color: item.inkColor
        opacity: item.iconOpacity
    }

    // Only active (open menu/popover) highlights a menu bar item, matching
    // macOS (hovering an idle menu bar item does not light its pill).

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        property bool cmdDragging: false
        property real dragStartX: 0
        property real dragStartY: 0

        onPressed: mouse => {
            cmdDragging = false;
            if (item.reorderable && mouse.button === Qt.LeftButton
                    && (mouse.modifiers & (Qt.MetaModifier | Qt.ControlModifier))) {
                cmdDragging = true;
                dragStartX = mouse.x;
                dragStartY = mouse.y;
                Popups.close();
                return;
            }
            if (mouse.button === Qt.MiddleButton) item.middlePressed();
            else if (mouse.button === Qt.RightButton && !item.menu) item.rightPressed();
            else if (item.menu) QsWindow.window.openFor(item, true);
            else if (mouse.button === Qt.LeftButton && (mouse.modifiers & Qt.AltModifier)) item.altPressed();
            else if (mouse.button === Qt.LeftButton) item.pressed();
        }
        onWheel: wheel => {
            const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
            if (dy !== 0) {
                item.wheelStepped(dy > 0 ? 1 : -1);
                wheel.accepted = true;
            }
        }
        onPositionChanged: mouse => {
            if (!cmdDragging) return;
            const dx = mouse.x - dragStartX;
            if (Math.abs(dx) >= 22) {
                item.reordered(dx > 0 ? 1 : -1);
                dragStartX = mouse.x;
            }
        }
        onReleased: mouse => {
            if (!cmdDragging) return;
            cmdDragging = false;
            if (mouse.y - dragStartY > 36)
                item.draggedOff();
        }
        // With a menu open, the title under the pointer opens its own.
        onEntered: {
            if (item.menu && Popups.menuOpen && Popups.owner !== item.owner && Popups.screen === QsWindow.window.screen)
                QsWindow.window.openFor(item, false);
        }
    }
}

import QtQuick
import Ambrosia

// VoiceOver Navigation Accessibility settings pane, pixel-matched to macOS 26
// VoiceOver Utility NavigationView.nib (607×442 pt).
Rectangle {
    id: root

    implicitWidth: 607
    implicitHeight: 442
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string initialPosition: "First item in window"
    property string groupingBehavior: "Bookend groups"
    property bool syncKeyboardFocus: false
    property string mousePointer: "Ignores VoiceOver cursor"
    property bool allowWrapping: false
    property bool skipRedundant: false
    property bool autoInteractTab: false
    property bool enableFastSearch: false
    property string fastSearchKey: "Left Command Key"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color popFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color divColor: Theme.dark ? "#393939" : "#dddddd"

    component NavPopup: Rectangle {
        property string title: ""
        height: 24; radius: 6; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: parent.title; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    Text { x: 100; y: 40; width: 214; height: 16; text: "Initial position of VoiceOver cursor:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 320; y: 36; width: 187; title: root.initialPosition }

    Text { x: 196.5; y: 74; width: 118; height: 16; text: "Grouping behavior:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 320; y: 70; width: 154.5; title: root.groupingBehavior }

    Rectangle { x: 100; y: 108.5; width: 407; height: 1; color: root.divColor }

    Rectangle { x: 142; y: 125; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.syncKeyboardFocus = !root.syncKeyboardFocus } }
    Text { x: 164; y: 125; height: 16; text: "Synchronize keyboard focus and VoiceOver cursor"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 142; y: 156; width: 93; height: 16; text: "Mouse pointer:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 241; y: 152; width: 201; title: root.mousePointer }

    Rectangle { x: 100; y: 190.5; width: 407; height: 1; color: root.divColor }

    Rectangle { x: 142; y: 207; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.allowWrapping = !root.allowWrapping } }
    Text { x: 164; y: 207; height: 16; text: "Allow cursor wrapping"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 142; y: 229; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.skipRedundant = !root.skipRedundant } }
    Text { x: 164; y: 229; height: 16; text: "Skip redundant labels"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 142; y: 251; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.autoInteractTab = !root.autoInteractTab } }
    Text { x: 164; y: 251; height: 16; text: "Automatically interact when using tab key"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 100; y: 281.5; width: 407; height: 1; color: root.divColor }

    Rectangle { x: 142; y: 298; width: 16; height: 16; radius: 4.5; color: root.ctrlBg; MouseArea { anchors.fill: parent; onClicked: root.enableFastSearch = !root.enableFastSearch } }
    Text { x: 164; y: 298; height: 16; text: "Enable fast searching:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 306; y: 294; width: 170.5; title: root.fastSearchKey }
}

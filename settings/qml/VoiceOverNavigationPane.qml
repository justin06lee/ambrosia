import QtQuick
import Ambrosia

// VoiceOver Navigation Accessibility settings pane, pixel-matched to macOS 27.3
// VoiceOver Utility NavigationView.nib (607×442 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 607
    implicitHeight: 442
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string initialPosition: "Keyboard focused item"
    property string groupingBehavior: "Bookend groups"
    property bool syncKeyboardFocus: false
    property string mousePointer: "Ignores VoiceOver cursor"
    property bool allowWrapping: false
    property bool skipRedundant: false
    property bool autoInteractTab: false
    property bool enableFastSearch: true
    property string fastSearchKey: "Left Command Key"

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color chkLabelInk: dark ? "#dedddd" : "#272727"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color ctrlOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popInk: dark ? "#e0e0e0" : "#242424"
    readonly property color divColor: dark ? "#3f3d3d" : "#e5e5e5"

    component NavCheck: Rectangle {
        property bool checked: false
        signal toggled()
        width: 16; height: 16; radius: 4.5
        color: checked ? root.ctrlOnBg : root.ctrlBg
        Canvas {
            id: navChk
            visible: parent.checked
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    component NavPopup: Rectangle {
        property string title: ""
        height: 24; radius: 6; color: root.popFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: parent.title; color: root.popInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            id: navChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.popInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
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

    NavCheck { x: 142; y: 125; checked: root.syncKeyboardFocus; onToggled: root.syncKeyboardFocus = !root.syncKeyboardFocus }
    Text { x: 164; y: 125; height: 16; text: "Synchronize keyboard focus and VoiceOver cursor"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 142; y: 156; width: 93; height: 16; text: "Mouse pointer:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 241; y: 152; width: 201; title: root.mousePointer }

    Rectangle { x: 100; y: 190.5; width: 407; height: 1; color: root.divColor }

    NavCheck { x: 142; y: 207; checked: root.allowWrapping; onToggled: root.allowWrapping = !root.allowWrapping }
    Text { x: 164; y: 207; height: 16; text: "Allow cursor wrapping"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    NavCheck { x: 142; y: 229; checked: root.skipRedundant; onToggled: root.skipRedundant = !root.skipRedundant }
    Text { x: 164; y: 229; height: 16; text: "Skip redundant labels"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    NavCheck { x: 142; y: 251; checked: root.autoInteractTab; onToggled: root.autoInteractTab = !root.autoInteractTab }
    Text { x: 164; y: 251; height: 16; text: "Automatically interact when using tab key"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 100; y: 281.5; width: 407; height: 1; color: root.divColor }

    NavCheck { x: 142; y: 298; checked: root.enableFastSearch; onToggled: root.enableFastSearch = !root.enableFastSearch }
    Text { x: 164; y: 298; height: 16; text: "Enable fast searching:"; color: root.chkLabelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    NavPopup { x: 306; y: 294; width: 170.5; title: root.fastSearchKey }
}

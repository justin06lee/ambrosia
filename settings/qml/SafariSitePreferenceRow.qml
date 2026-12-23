// SafariSitePreferenceRow.qml — macOS 27.3 Safari Per-Website Settings popup row
// Nib: Safari.framework/PreferencesPopoverPopUpItemViewController.nib (524x24)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 524
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string preferenceLabel: "Content Blockers:"
    property string selectedValue: "On"

    signal popupClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#d2d2d2" : "#404040"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 89; y: 4; width: 173
        horizontalAlignment: Text.AlignRight
        text: root.matchNib ? "Preference (do not localize):" : root.preferenceLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 263; y: 0; width: 57.5; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill
        Text {
            visible: !root.matchNib
            anchors.verticalCenter: parent.verticalCenter
            x: 8; width: parent.width - 24
            text: root.selectedValue
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
            elide: Text.ElideRight
        }
        Canvas {
            id: popChev
            x: parent.width - 17; y: 5; width: 12; height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.2)
                ctx.lineTo(6.0, 2.2)
                ctx.lineTo(9.0, 5.2)
                ctx.moveTo(3.0, 8.8)
                ctx.lineTo(6.0, 11.8)
                ctx.lineTo(9.0, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { popChev.requestPaint() }
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.popupClicked()
        }
    }
}

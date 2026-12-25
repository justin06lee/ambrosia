import QtQuick
import Ambrosia

// Archive Utility Settings pane, pixel-matched to macOS 27.3
// Archive Utility.app SettingsWindow.nib (476×289 pt).
Rectangle {
    id: root

    implicitWidth: 476
    implicitHeight: 289
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string saveExpanded: "into same directory as archive"
    property string afterExpanding: "move archive to Trash"
    property bool revealExpanded: false
    property bool keepExpanding: false
    property string saveArchives: "into same directory as files being archived"
    property string archiveFormat: "compressed archive"
    property string afterArchiving: "leave files alone"
    property bool revealArchive: false

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkOnTick: dark ? "#e5e5e5" : "#262626"

    component PopUp: Rectangle {
        id: pu
        property string value: ""
        height: 24; radius: 7
        color: root.ctrlFill
        Text {
            x: 11; y: 0; width: parent.width - 28; height: 24
            text: pu.value
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    component CheckBox: Item {
        id: cb
        property string label: ""
        property bool checked: false
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: cb.checked ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: cb.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: cb.label
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cb.checked = !cb.checked }
    }

    Text { x: 18; y: 24; width: 127; height: 16; text: "Save expanded files:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 153; y: 20; width: 229.5; value: root.saveExpanded }

    Text { x: 18; y: 58; width: 127; height: 16; text: "After expanding:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 153; y: 54; width: 180.5; value: root.afterExpanding }

    CheckBox { x: 153; y: 86; width: 227.5; label: "Reveal expanded item(s) in Finder"; checked: root.revealExpanded; onCheckedChanged: root.revealExpanded = checked }
    CheckBox { x: 153; y: 108; width: 184.5; label: "Keep expanding if possible"; checked: root.keepExpanding; onCheckedChanged: root.keepExpanding = checked }

    Rectangle { x: 0; y: 131.5; width: 476; height: 1; color: root.dividerColor }

    Text { x: 18; y: 157; width: 127; height: 16; text: "Save archives:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 153; y: 153; width: 303; value: root.saveArchives }

    Text { x: 18; y: 191; width: 127; height: 16; text: "Use archive format:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 153; y: 187; width: 197; value: root.archiveFormat }

    Text { x: 18; y: 225; width: 127; height: 16; text: "After archiving:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PopUp { x: 153; y: 221; width: 169.5; value: root.afterArchiving }

    CheckBox { x: 153; y: 253; width: 165.5; label: "Reveal archive in Finder"; checked: root.revealArchive; onCheckedChanged: root.revealArchive = checked }
}

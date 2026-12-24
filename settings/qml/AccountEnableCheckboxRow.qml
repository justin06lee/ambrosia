// AccountEnableCheckboxRow — macOS 27.3 ACUIAccountInfoViewController-view-419x26
// Internet Accounts enable toggle row with macOS 27.3 rounded checkbox.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 419
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property bool matchNib: false
    property bool checked: !matchNib
    property string label: "Enable this account"
    signal toggled(bool checked)

    onIsDarkChanged: cbGlyph.requestPaint()
    onCheckedChanged: cbGlyph.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Item {
        x: 15; y: 5; width: 145; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.checked
                ? "#017aff"
                : (root.isDark ? "#3f3e3e" : "#ededed")

            Canvas {
                id: cbGlyph
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    if (!root.checked) return
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.2)
                    ctx.lineTo(6.9, 11.2)
                    ctx.lineTo(11.8, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0
            text: root.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.isDark ? "#e3e3e3" : "#343434"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}

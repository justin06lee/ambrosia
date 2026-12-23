import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string commentText: ""
    property bool appendToExisting: false

    implicitWidth: 483
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color checkOff: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: root.dark ? "#434141" : "#dbdbdb"
    readonly property color checkTick: root.dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Rectangle {
        x: 9; y: 9; width: 465; height: 34; radius: 7
        color: root.fieldRim
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2; radius: 6
            color: root.fieldFill
            TextEdit {
                anchors.fill: parent; anchors.margins: 4
                text: root.commentText; onTextChanged: root.commentText = text
                color: root.primaryText; font.family: Theme.uiFont; font.pixelSize: 11
                wrapMode: TextEdit.Wrap; renderType: Text.NativeRendering; clip: true
            }
        }
    }

    Item {
        x: 10; y: 50; width: 185; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.appendToExisting ? root.checkOn : root.checkOff
            Canvas {
                anchors.fill: parent
                visible: root.appendToExisting
                property color ink: root.checkTick
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(5.8, 9.8); ctx.lineTo(10.4, 4.3); ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 0; width: 167; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Append to existing comments"
            color: root.btnText; font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.appendToExisting = !root.appendToExisting }
    }
}

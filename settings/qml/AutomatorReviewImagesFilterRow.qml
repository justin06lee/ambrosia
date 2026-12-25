import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 409
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property bool approved: true
    property bool rejected: false
    property bool skipped: false
    signal filterChanged(bool approved, bool rejected, bool skipped)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 10.5
        text: "Return:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    component InlineCheck: Item {
        id: ic
        property string label: ""
        property bool checked: false
        signal toggled(bool v)

        y: 10
        height: 14
        width: 112

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: ic.checked
                   ? (root.dk ? "#434141" : "#dbdbdb")
                   : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: icTick
                anchors.fill: parent
                visible: ic.checked
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { icTick.requestPaint() }
                }
                Connections {
                    target: ic
                    function onCheckedChanged() { icTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: ic.label
            color: root.dk ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                ic.checked = !ic.checked
                ic.toggled(ic.checked)
            }
        }
    }

    InlineCheck {
        x: 56.5
        label: "Approved images"
        checked: root.approved
        onToggled: function(v) { root.approved = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }

    InlineCheck {
        x: 174
        label: "Rejected images"
        checked: root.rejected
        onToggled: function(v) { root.rejected = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }

    InlineCheck {
        x: 287
        label: "Skipped images"
        checked: root.skipped
        onToggled: function(v) { root.skipped = v; root.filterChanged(root.approved, root.rejected, root.skipped) }
    }
}

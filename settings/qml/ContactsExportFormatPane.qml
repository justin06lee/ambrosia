import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 507
    implicitHeight: 254
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property var formats: ["Formatted Text", "Spreadsheet (tabs)", "Comma Separated Values (CSV)", "vCard"]
    property int formatIndex: 0
    property bool addLabels: false
    property bool combineNames: false
    signal formatSelected(int index, string name)
    signal selectAllRequested()
    signal deselectAllRequested()

    onDkChanged: chvCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 13
        text: "Export Format:"
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 94
        y: 10
        width: 159
        height: 20
        radius: 5
        color: popArea.pressed
               ? (root.dk ? "#474646" : "#dfdfdf")
               : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: root.formats[root.formatIndex] || ""
            color: root.dk ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        Canvas {
            id: chvCanvas
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e5e5e5" : "#303030"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.4)
                ctx.lineTo(5.6, 1.8)
                ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6)
                ctx.lineTo(5.6, 10.2)
                ctx.lineTo(8.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.formatIndex = (root.formatIndex + 1) % root.formats.length
                root.formatSelected(root.formatIndex, root.formats[root.formatIndex])
            }
        }
    }

    // Left zebra-striped field list
    Rectangle {
        x: 10
        y: 38
        width: 167
        height: 179
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"
        clip: true

        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true

            Repeater {
                model: 12
                Rectangle {
                    x: 0
                    y: index * 16
                    width: parent.width
                    height: 16
                    color: (index % 2 === 1)
                           ? (root.dk ? "#2d2d2d" : "#f4f5f5")
                           : (root.dk ? "#1e1e1e" : "#ffffff")
                }
            }
        }
    }

    // Right preview pane
    Rectangle {
        x: 185
        y: 37
        width: 198.5
        height: 180
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"
    }

    component SmallBtn: Rectangle {
        id: sb
        property string label: ""
        signal clicked()

        y: 225
        height: 20
        radius: 5
        color: sbArea.pressed
               ? (root.dk ? "#474646" : "#dfdfdf")
               : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: sb.label
            color: root.dk ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            id: sbArea
            anchors.fill: parent
            onClicked: sb.clicked()
        }
    }

    SmallBtn {
        x: 10
        width: 69.5
        label: "Select All"
        onClicked: root.selectAllRequested()
    }

    SmallBtn {
        x: 87.5
        width: 82.5
        label: "Deselect All"
        onClicked: root.deselectAllRequested()
    }

    component OptCheck: Item {
        id: oc
        property string label: ""
        property bool checked: false
        signal toggled(bool v)

        y: 228
        height: 14
        width: 115

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: oc.checked
                   ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                   : (root.dk ? "#403f3f" : "#ebebeb")
        }

        Text {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            text: oc.label
            color: root.dk ? "#e3e3e3" : "#343434"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                oc.checked = !oc.checked
                oc.toggled(oc.checked)
            }
        }
    }

    OptCheck {
        x: 185
        label: "Add Labels"
        checked: root.addLabels
        onToggled: function(v) { root.addLabels = v }
    }

    OptCheck {
        x: 269.5
        label: "Combine Names"
        checked: root.combineNames
        onToggled: function(v) { root.combineNames = v }
    }
}

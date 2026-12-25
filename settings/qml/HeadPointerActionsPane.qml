// macOS 27.3 Accessibility Head Pointer Actions tab pane (UAPHeadMouseViewController-Actions_t0i1-475x208).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 475
    implicitHeight: 208
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool matchNib: false
    property bool pauseResumeEnabled: true
    property string pauseResumeBinding: "Unassigned"
    property bool recalibrateEnabled: true
    property string recalibrateBinding: "Unassigned"

    signal pauseResumeToggled(bool enabled)
    signal recalibrateToggled(bool enabled)
    signal assignPauseResumeRequested()
    signal assignRecalibrateRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component ActionBlock: Item {
        id: ab
        property string title: ""
        property string bindingLabel: "Unassigned"
        property bool checked: true
        signal toggled(bool next)
        signal assignClicked()
        x: 20
        width: 435
        height: 46

        Rectangle {
            x: 0; y: 4; width: 16; height: 16; radius: 4
            color: ab.checked
                   ? (root.matchNib ? (root.dark ? "#434141" : "#dbdbdb") : "#017aff")
                   : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: hpTick
                anchors.fill: parent
                visible: ab.checked
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.matchNib ? (dk ? "#e3e2e2" : "#212121") : "#ffffff"
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: ab.toggled(!ab.checked)
            }
        }

        Text {
            x: 22
            y: 4.5
            text: ab.title
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: ab.toggled(!ab.checked)
            }
        }

        Text {
            x: 20.5
            y: 28
            text: ab.bindingLabel
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 360
            y: 0
            width: 75
            height: 24
            radius: 6
            color: root.dark ? "#363636" : "#efefef"

            Text {
                anchors.centerIn: parent
                text: "Assign..."
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e0e0e0" : "#242424"
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: ab.assignClicked()
            }
        }
    }

    ActionBlock {
        y: 16
        title: "Use a switch or facial expression to pause or resume"
        bindingLabel: root.pauseResumeBinding
        checked: root.pauseResumeEnabled
        onToggled: function(next) {
            root.pauseResumeEnabled = next
            root.pauseResumeToggled(next)
        }
        onAssignClicked: root.assignPauseResumeRequested()
    }

    ActionBlock {
        y: 76
        title: "Use a switch or facial expression to recalibrate"
        bindingLabel: root.recalibrateBinding
        checked: root.recalibrateEnabled
        onToggled: function(next) {
            root.recalibrateEnabled = next
            root.recalibrateToggled(next)
        }
        onAssignClicked: root.assignRecalibrateRequested()
    }
}

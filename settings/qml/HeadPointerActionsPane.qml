// macOS 26 Accessibility Head Pointer Actions tab pane (UAPHeadMouseViewController-Actions_t0i1-475x208).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 475
    implicitHeight: 208

    property bool isDark: Theme.dark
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
        color: root.isDark ? "#1e1e1e" : "#ffffff"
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
                   ? (root.isDark ? "#484848" : "#e2e2e2")
                   : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: hpTick
                anchors.fill: parent
                visible: ab.checked
                property bool dk: root.isDark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#efefef" : "#222222"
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
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering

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
            font.pixelSize: 12
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 360
            y: 0
            width: 75
            height: 24
            radius: 6
            color: root.isDark ? "#363636" : "#efefef"

            Text {
                anchors.centerIn: parent
                text: "Assign..."
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.isDark ? "#e6e6e6" : "#1f1f1f"
                renderType: Text.QtRendering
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

// macOS 26 VoiceOver Utility Commanders Quick Nav tab pane (Commanders-QuickNavTab-QuickNav_t0i0-607x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 607
    implicitHeight: 370

    property bool isDark: Theme.dark
    property bool arrowKeyQuickNav: false
    property bool singleKeyQuickNav: false
    property bool allowTypingInTextFields: false
    property var arrowPressActions: ["Toggle arrow-key and single-key Quick Nav", "Toggle arrow-key Quick Nav", "Do nothing"]
    property int arrowPressIndex: 0
    property var toggleFeedbackOptions: ["Speak", "Play Sound", "Do Nothing"]
    property int toggleFeedbackIndex: 0

    signal optionChanged(string key, var value)
    signal assignCommandsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component CheckOpt: Item {
        id: co
        property string label: ""
        property bool checked: false
        signal toggled(bool next)
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: co.checked
                   ? (root.isDark ? "#484848" : "#e2e2e2")
                   : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: qnTick
                anchors.fill: parent
                visible: co.checked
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
        }

        Text {
            x: 22
            y: 0.5
            text: co.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fbfbfb" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: co.toggled(!co.checked)
        }
    }

    component PopupBtn: Rectangle {
        id: pb
        property string label: ""
        signal triggered()
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 11
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: pb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: pbChev
            width: 8
            height: 12
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = dk ? "#e6e6e6" : "#1f1f1f"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5); ctx.lineTo(4, 2); ctx.lineTo(6.5, 4.5)
                ctx.moveTo(1.5, 7.5); ctx.lineTo(4, 10); ctx.lineTo(6.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: pb.triggered()
        }
    }

    CheckOpt {
        x: 20; y: 20; width: 220
        label: "Enable arrow-key Quick Nav"
        checked: root.arrowKeyQuickNav
        onToggled: function(next) {
            root.arrowKeyQuickNav = next
            root.optionChanged("arrowKeyQuickNav", next)
        }
    }

    CheckOpt {
        x: 20; y: 44; width: 220
        label: "Enable single-key Quick Nav"
        checked: root.singleKeyQuickNav
        onToggled: function(next) {
            root.singleKeyQuickNav = next
            root.optionChanged("singleKeyQuickNav", next)
        }
    }

    Rectangle {
        x: 20
        y: 67.5
        width: 567
        height: 1
        color: root.isDark ? "#424242" : "#eaeaea"
    }

    CheckOpt {
        x: 93.5; y: 118; width: 430
        label: "Always allow typing in text fields while using single-key Quick Nav"
        checked: root.allowTypingInTextFields
        onToggled: function(next) {
            root.allowTypingInTextFields = next
            root.optionChanged("allowTypingInTextFields", next)
        }
    }

    Text {
        x: 40
        y: 146
        width: 291.5
        horizontalAlignment: Text.AlignRight
        text: "When left and right arrow keys are pressed:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    PopupBtn {
        x: 339.5; y: 142; width: 200
        label: root.arrowPressActions[root.arrowPressIndex]
        onTriggered: {
            root.arrowPressIndex = (root.arrowPressIndex + 1) % root.arrowPressActions.length
            root.optionChanged("arrowPressIndex", root.arrowPressIndex)
        }
    }

    Text {
        x: 120
        y: 178
        width: 205.5
        horizontalAlignment: Text.AlignRight
        text: "When toggling Quick Nav:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    PopupBtn {
        x: 333.5; y: 174; width: 106
        label: root.toggleFeedbackOptions[root.toggleFeedbackIndex]
        onTriggered: {
            root.toggleFeedbackIndex = (root.toggleFeedbackIndex + 1) % root.toggleFeedbackOptions.length
            root.optionChanged("toggleFeedbackIndex", root.toggleFeedbackIndex)
        }
    }

    Rectangle {
        x: 230
        y: 228
        width: 147
        height: 24
        radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Assign Commands..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.assignCommandsRequested()
        }
    }
}

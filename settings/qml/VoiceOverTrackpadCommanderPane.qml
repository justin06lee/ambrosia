// macOS 27.3 VoiceOver Utility Commanders Trackpad tab pane (Commanders-TrackpadTab.nib, 552×371).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 552
    implicitHeight: 371

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool enableTrackpadCommander: false
    property bool autoSelectListItems: false
    property bool pauseSpeechWhenNotTouching: false
    property bool scrollMovesContent: false

    signal optionChanged(string key, bool enabled)
    signal assignCommandsRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckRow: Item {
        id: cr
        property string label: ""
        property bool checked: false
        signal toggled(bool next)
        height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: cr.checked
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: tpTick
                anchors.fill: parent
                visible: cr.checked
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = dk ? "#e3e2e2" : "#212121"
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
            text: cr.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: cr.toggled(!cr.checked)
        }
    }

    CheckRow {
        x: 20; y: 20; width: 220
        label: "Enable Trackpad Commander"
        checked: root.enableTrackpadCommander
        onToggled: function(next) {
            root.enableTrackpadCommander = next
            root.optionChanged("enableTrackpadCommander", next)
        }
    }

    Rectangle {
        x: 20
        y: 43.5
        width: 512
        height: 1
        color: root.dark ? "#424242" : "#eaeaea"
    }

    CheckRow {
        x: 115; y: 128.5; width: 320
        label: "Automatically select items in lists and tables"
        checked: root.autoSelectListItems
        onToggled: function(next) {
            root.autoSelectListItems = next
            root.optionChanged("autoSelectListItems", next)
        }
    }

    CheckRow {
        x: 115; y: 150.5; width: 320
        label: "Pause speech when not touching the trackpad"
        checked: root.pauseSpeechWhenNotTouching
        onToggled: function(next) {
            root.pauseSpeechWhenNotTouching = next
            root.optionChanged("pauseSpeechWhenNotTouching", next)
        }
    }

    CheckRow {
        x: 115; y: 172.5; width: 340
        label: "Scroll gesture moves content instead of scroll bar"
        checked: root.scrollMovesContent
        onToggled: function(next) {
            root.scrollMovesContent = next
            root.optionChanged("scrollMovesContent", next)
        }
    }

    Rectangle {
        x: 202.5
        y: 218.5
        width: 147
        height: 24
        radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Assign Commands..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e4e4e4" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.assignCommandsRequested()
        }
    }
}

// macOS 27.3 Golden Gate VoiceOver Utility Verbosity Hints tab pane (Verbosity-HintsTab, 546x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 370

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property bool speakInstructions: false
    property var helpTagOptions: ["Speak Notification", "Play Tone", "Do Nothing"]
    property int helpTagIndex: 0
    property var customActionOptions: ["Speak Actions", "Play Tone", "Do Nothing"]
    property int customActionIndex: 0
    property var moreContentOptions: ["Speak Custom Content", "Play Tone", "Do Nothing"]
    property int moreContentIndex: 0
    property real hintDelay: 0.061
    property bool appendPhonetic: false
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        width: 400; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    component PopupRow: Item {
        property string label: ""
        property var items: []
        property int currentIndex: 0
        signal picked(int index)
        width: 546; height: 24

        Text {
            x: 20; width: 243.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 272; y: 0; width: 218; height: 24; radius: 6
            color: root.dark ? "#363636" : "#efefef"

            Text {
                x: 12; width: parent.width - 30
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: parent.parent.items[parent.parent.currentIndex] || ""
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: root.dark ? "#e4e4e4" : "#303030"
                renderType: Text.NativeRendering
            }

            Canvas {
                id: chev
                x: parent.width - 19; y: 4; width: 13; height: 16
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                    ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.parent.picked((parent.parent.currentIndex + 1) % parent.parent.items.length)
            }
        }
    }

    CheckControl {
        x: 61; y: 80
        label: "Speak instructions for using the item in the VoiceOver cursor"
        checked: root.speakInstructions
        onToggled: { root.speakInstructions = !root.speakInstructions; root.settingsEdited() }
    }

    PopupRow { y: 116; label: "When an item has a help tag:"; items: root.helpTagOptions; currentIndex: root.helpTagIndex; onPicked: function(i) { root.helpTagIndex = i; root.settingsEdited() } }
    PopupRow { y: 148; label: "When an item has custom actions:"; items: root.customActionOptions; currentIndex: root.customActionIndex; onPicked: function(i) { root.customActionIndex = i; root.settingsEdited() } }
    PopupRow { y: 180; label: "When an item has more content:"; items: root.moreContentOptions; currentIndex: root.moreContentIndex; onPicked: function(i) { root.moreContentIndex = i; root.settingsEdited() } }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 244.5
        text: "Speak hints after delay:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        id: delaySlider
        x: 165; y: 270; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.hintDelay + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 5
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 4.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.hintDelay
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.hintDelay = Math.max(0, Math.min(1, (mx - 10) / (delaySlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 159; y: 295
        text: "Short"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 342; y: 295; width: 43.5
        horizontalAlignment: Text.AlignRight
        text: "Long"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    CheckControl {
        x: 105.5; y: 331
        label: "Append phonetic pronunciation to single characters"
        checked: root.appendPhonetic
        onToggled: { root.appendPhonetic = !root.appendPhonetic; root.settingsEdited() }
    }
}

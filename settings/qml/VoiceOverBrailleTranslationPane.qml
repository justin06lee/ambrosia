// macOS 27.3 VoiceOver Utility Braille Translation tab pane (LegacyBraille-TranslationTab.nib, 576×380).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 576
    implicitHeight: 380

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var outputOptions: ["Eight Dot", "Six Dot", "Contracted"]
    property int outputIndex: 0
    property var inputOptions: ["Six Dot", "Eight Dot", "Contracted"]
    property int inputIndex: 0
    property var translateAfterOptions: ["typing whitespace", "immediately", "pressing return"]
    property int translateAfterIndex: 0
    property bool nemethCode: true
    property var brailleTables: []
    property int selectedTableIndex: -1
    signal addTableClicked()
    signal removeTableClicked()
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component PopupRow: Item {
        property string label: ""
        property var items: []
        property int currentIndex: 0
        signal picked(int index)
        width: 576; height: 24

        Text {
            x: 20; width: 159.5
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
            x: 187.5; y: 0; width: 172.5; height: 24; radius: 6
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

    PopupRow { y: 13; label: "Output:"; items: root.outputOptions; currentIndex: root.outputIndex; onPicked: function(i) { root.outputIndex = i; root.settingsEdited() } }
    PopupRow { y: 47; label: "Input:"; items: root.inputOptions; currentIndex: root.inputIndex; onPicked: function(i) { root.inputIndex = i; root.settingsEdited() } }
    PopupRow { y: 81; label: "Translate after:"; items: root.translateAfterOptions; currentIndex: root.translateAfterIndex; onPicked: function(i) { root.translateAfterIndex = i; root.settingsEdited() } }

    // Equations use Nemeth Code
    Item {
        x: 166; y: 119; width: 220; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.nemethCode
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: nemChk
                anchors.fill: parent
                visible: root.nemethCode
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
            text: "Equations use Nemeth Code"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e3e3e3" : "#343434"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.nemethCode = !root.nemethCode
                root.settingsEdited()
            }
        }
    }

    // Rotor instructions
    Text {
        x: 88; y: 135.5; width: 405
        wrapMode: Text.WordWrap
        text: "Choose tables to add to the Braille Table rotor. Switch tables in\nthe rotor using ⌃⌥⌘⇧← or ⌃⌥⌘⇧→."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Braille Table rotor list box
    Rectangle {
        x: 87; y: 173; width: 402; height: 162
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.brailleTables
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: root.selectedTableIndex === index ? Theme.accent.bg : "transparent"

                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(parent.modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.selectedTableIndex === index ? "#ffffff" : (root.dark ? "#e4e4e4" : "#303030")
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedTableIndex = index
                }
            }
        }
    }

    // Add / Remove segmented bar
    Rectangle {
        x: 87; y: 343; width: 48; height: 24; radius: 6
        color: root.dark ? "#363636" : "#efefef"

        Rectangle {
            x: 23.5; y: 5; width: 1; height: 14
            color: root.dark ? "#5a5959" : "#cfcfcf"
        }

        Canvas {
            id: plusMinus
            anchors.fill: parent
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                // Plus at x=12, y=12
                ctx.moveTo(7.5, 12.0); ctx.lineTo(16.5, 12.0)
                ctx.moveTo(12.0, 7.5); ctx.lineTo(12.0, 16.5)
                // Minus at x=36, y=12
                ctx.moveTo(31.5, 12.0); ctx.lineTo(40.5, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(e) {
                if (e.x < 24) root.addTableClicked()
                else root.removeTableClicked()
            }
        }
    }
}

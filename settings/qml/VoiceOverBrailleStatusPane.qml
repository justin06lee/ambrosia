// macOS 27.3 VoiceOver Utility Braille Status tab pane (Braille-StatusTab.nib, 556×389).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 556
    implicitHeight: 389

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool showGeneralStatus: true
    property bool showExtendedGeneralStatus: false
    property bool showTextStyle: false
    property bool showExtendedTextStyle: false
    property string brailleDisplayName: "ACME Display Pro 40 (40 cells)"
    property int statusSide: -1
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 189; width: 265; height: 16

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

    component RadioControl: Item {
        property string label: ""
        property bool selected: false
        signal picked()
        width: 55; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.selected
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#3d3d3d" : "#ebebeb")

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.dark ? "#e3e2e2" : "#212121"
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
            onClicked: parent.picked()
        }
    }

    CheckControl { y: 29; label: "Show general display status"; checked: root.showGeneralStatus; onToggled: { root.showGeneralStatus = !root.showGeneralStatus; root.settingsEdited() } }
    CheckControl { y: 51; label: "Show extended general display status"; checked: root.showExtendedGeneralStatus; onToggled: { root.showExtendedGeneralStatus = !root.showExtendedGeneralStatus; root.settingsEdited() } }
    CheckControl { y: 73; label: "Show text style"; checked: root.showTextStyle; onToggled: { root.showTextStyle = !root.showTextStyle; root.settingsEdited() } }
    CheckControl { y: 95; label: "Show extended text style"; checked: root.showExtendedTextStyle; onToggled: { root.showExtendedTextStyle = !root.showExtendedTextStyle; root.settingsEdited() } }

    Text {
        x: 20; y: 132; width: 160.5
        horizontalAlignment: Text.AlignRight
        text: "Braille Display:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 189; y: 132; width: 340
        elide: Text.ElideRight
        text: root.brailleDisplayName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#8e8e8e" : "#a2a2a2"
        renderType: Text.NativeRendering
    }

    Text {
        x: 20; y: 164; width: 160.5
        horizontalAlignment: Text.AlignRight
        text: "Show status on the:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    RadioControl {
        x: 189; y: 164; label: "Left"
        selected: root.statusSide === 0
        onPicked: { root.statusSide = 0; root.settingsEdited() }
    }

    RadioControl {
        x: 243; y: 164; label: "Right"
        selected: root.statusSide === 1
        onPicked: { root.statusSide = 1; root.settingsEdited() }
    }
}

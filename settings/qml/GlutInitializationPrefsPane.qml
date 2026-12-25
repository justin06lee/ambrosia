// macOS 27.3 GLUT Preferences Initialization tab pane (GLUTPreferences.nib, 328×267).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 328
    implicitHeight: 267

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string geomWidth: ""
    property string geomHeight: ""
    property string geomX: ""
    property string geomY: ""
    property bool useMacCoordinates: false
    property bool useExtendedDesktop: false
    property bool defaultIconicWindows: false
    property bool syncToVbl: false
    property bool useCwd: false
    property bool debugMode: false
    property bool captureSingleDisplay: false
    property string gamemodeFade: ""
    property string menuIdleInterval: ""
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    component SmallField: Rectangle {
        property string value: ""
        signal edited(string text)
        height: 24; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: parent.value
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextEdited: parent.edited(text)
        }
    }

    component CheckControl: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        x: 20; width: 290; height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 3.5
            color: parent.checked
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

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
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.3, 7.2); ctx.lineTo(5.9, 10.0); ctx.lineTo(10.7, 4.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.toggled()
        }
    }

    // Default Geometry row
    Text {
        x: 20; y: 20.5
        text: "Default Geometry:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
    SmallField { x: 118; y: 15; width: 37; value: root.geomWidth; onEdited: function(t) { root.geomWidth = t; root.settingsEdited() } }
    Text { x: 157; y: 20.5; text: "x"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
    SmallField { x: 165; y: 15; width: 37; value: root.geomHeight; onEdited: function(t) { root.geomHeight = t; root.settingsEdited() } }
    Text { x: 204.5; y: 20.5; text: "@"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
    SmallField { x: 216.5; y: 15; width: 37; value: root.geomX; onEdited: function(t) { root.geomX = t; root.settingsEdited() } }
    Text { x: 255.5; y: 20.5; text: "x"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
    SmallField { x: 263.5; y: 15; width: 37; value: root.geomY; onEdited: function(t) { root.geomY = t; root.settingsEdited() } }

    // 7 checkboxes
    CheckControl { y: 45; label: "Use macOS Coordinates"; checked: root.useMacCoordinates; onToggled: { root.useMacCoordinates = !root.useMacCoordinates; root.settingsEdited() } }
    CheckControl { y: 67; label: "Use Extended Desktop"; checked: root.useExtendedDesktop; onToggled: { root.useExtendedDesktop = !root.useExtendedDesktop; root.settingsEdited() } }
    CheckControl { y: 89; label: "Default Iconic Windows"; checked: root.defaultIconicWindows; onToggled: { root.defaultIconicWindows = !root.defaultIconicWindows; root.settingsEdited() } }
    CheckControl { y: 111; label: "Default Synchronize to Vertical Blank"; checked: root.syncToVbl; onToggled: { root.syncToVbl = !root.syncToVbl; root.settingsEdited() } }
    CheckControl { y: 133; label: "Use Current Working Directory"; checked: root.useCwd; onToggled: { root.useCwd = !root.useCwd; root.settingsEdited() } }
    CheckControl { y: 155; label: "Debug Mode"; checked: root.debugMode; onToggled: { root.debugMode = !root.debugMode; root.settingsEdited() } }
    CheckControl { y: 177; label: "Gamemode Captures Single Display"; checked: root.captureSingleDisplay; onToggled: { root.captureSingleDisplay = !root.captureSingleDisplay; root.settingsEdited() } }

    // Gamemode Fade
    Text { x: 20; y: 203.5; text: "Gamemode Fade:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
    SmallField { x: 124; y: 198; width: 47; value: root.gamemodeFade; onEdited: function(t) { root.gamemodeFade = t; root.settingsEdited() } }
    Text { x: 174; y: 203.5; text: "seconds"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }

    // Menu Idle Interval
    Text { x: 20; y: 233.5; text: "Menu Idle Interval:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
    SmallField { x: 124; y: 228; width: 47; value: root.menuIdleInterval; onEdited: function(t) { root.menuIdleInterval = t; root.settingsEdited() } }
    Text { x: 174; y: 233.5; text: "seconds"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fbfbfb" : "#050505"; renderType: Text.NativeRendering }
}

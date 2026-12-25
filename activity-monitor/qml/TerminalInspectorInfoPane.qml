import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Inspector -> Info tab
// (TTInspector.nib -> Info tab, 279x505).
Item {
    id: root
    implicitWidth: 279
    implicitHeight: 505

    property bool dark: Theme.dark
    property string windowTitleText: "Window Title"
    property string tabTitleText: "Tab Title"
    property string columnsText: ""
    property string rowsText: ""
    property color backgroundColor: "#1537ff"
    property string directoryText: ""
    property string documentText: ""
    property string ttyText: ""
    property string commandText: ""
    property string shellText: ""
    property string scriptText: ""

    signal clearDirectoryClicked()
    signal clearDocumentClicked()
    signal processActionsClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cwRing: dark ? "#393838" : "#e6e6e6"
    readonly property color cwInnerBorder: dark ? "#455cff" : "#000be3"
    readonly property color clearBadgeBg: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color hdrRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrDiv: dark ? "#444444" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SmallField: Rectangle {
        property string value: ""
        signal edited(string t)
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: parent.value
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            onTextEdited: parent.edited(text)
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    component ClearBadge: Item {
        signal clicked()
        width: 11; height: 11
        Rectangle {
            anchors.fill: parent
            radius: 5.5
            color: root.clearBadgeBg
            Canvas {
                anchors.fill: parent
                property color ink: root.bgColor
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.25
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.3, 3.3); ctx.lineTo(7.7, 7.7)
                    ctx.moveTo(7.7, 3.3); ctx.lineTo(3.3, 7.7)
                    ctx.stroke()
                }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    // Title section
    Text { x: 17; y: 6; width: 45; height: 14; text: "Title"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallField { x: 16; y: 27; width: 247; value: root.windowTitleText; onEdited: (t) => root.windowTitleText = t }
    SmallField { x: 16; y: 57; width: 247; value: root.tabTitleText; onEdited: (t) => root.tabTitleText = t }

    // Window section
    Text { x: 17; y: 96; width: 65; height: 14; text: "Window"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 118; width: 70; height: 14; text: "Columns:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallField { x: 90; y: 113; width: 52; value: root.columnsText; onEdited: (t) => root.columnsText = t }
    Text { x: 170; y: 118; width: 35.5; height: 14; text: "Rows:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    SmallField { x: 210.5; y: 113; width: 52; value: root.rowsText; onEdited: (t) => root.rowsText = t }

    Text { x: 15; y: 147; width: 70; height: 14; text: "Background:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Rectangle {
        x: 91; y: 144; width: 28; height: 20; radius: 10
        color: root.cwRing
        Rectangle {
            x: 3; y: 3; width: 22; height: 14; radius: 7
            color: root.backgroundColor
            border.width: 1
            border.color: root.cwInnerBorder
        }
    }

    // Locations section
    Text { x: 17; y: 180; width: 75; height: 14; text: "Locations"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 199; width: 61.5; height: 14; text: "Directory:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80.5; y: 199; width: 162.5; height: 14; text: root.directoryText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    ClearBadge { x: 250; y: 201; onClicked: root.clearDirectoryClicked() }

    Text { x: 15; y: 218; width: 61.5; height: 14; text: "Document:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80.5; y: 218; width: 162.5; height: 14; text: root.documentText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    ClearBadge { x: 250; y: 220; onClicked: root.clearDocumentClicked() }

    // Login section
    Text { x: 17; y: 248; width: 55; height: 14; text: "Login"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 267; width: 61; height: 14; text: "TTY:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80; y: 267; width: 184; height: 14; text: root.ttyText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 286; width: 61; height: 14; text: "Command:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80; y: 286; width: 184; height: 14; text: root.commandText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 305; width: 61; height: 14; text: "Shell:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80; y: 305; width: 184; height: 14; text: root.shellText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 15; y: 324; width: 61; height: 14; text: "Script:"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    Text { x: 80; y: 324; width: 184; height: 14; text: root.scriptText; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    // Running Processes section
    Text { x: 17; y: 353; width: 120; height: 14; text: "Running Processes"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }

    // Action (...) + down chevron pill at (209.5, 350) 52.5x20
    Rectangle {
        x: 209.5; y: 350; width: 52.5; height: 20; radius: 5
        color: actMa.pressed ? root.btnPressed : root.btnBg
        Canvas {
            anchors.fill: parent
            property color ink: root.textControl
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.arc(16.5, 10, 5.5, 0, Math.PI * 2)
                ctx.stroke()
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(16.5 + i * 2.6, 10, 0.8, 0, Math.PI * 2)
                    ctx.fill()
                }
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(38.0, 8.6)
                ctx.lineTo(40.7, 11.4)
                ctx.lineTo(43.4, 8.6)
                ctx.stroke()
            }
        }
        MouseArea { id: actMa; anchors.fill: parent; onClicked: root.processActionsClicked() }
    }

    // Headered zebra table well (17, 375, 245x113)
    Rectangle {
        x: 17; y: 375; width: 245; height: 113
        color: root.tableBorder
        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true

            Rectangle {
                x: 0; y: 0; width: parent.width; height: 27
                color: root.rowEven
                Text { x: 0; y: 0; width: 22; height: 27; text: "•"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
                Rectangle { x: 22; y: 6; width: 1; height: 15; color: root.hdrDiv }
                Text { x: 28; y: 0; width: 130; height: 27; text: "Process"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
                Rectangle { x: 161; y: 6; width: 1; height: 15; color: root.hdrDiv }
                Text { x: 162; y: 0; width: 44; height: 27; text: "ID"; color: root.textPrimary; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
                Rectangle { x: 213; y: 6; width: 1; height: 15; color: root.hdrDiv }
            }
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrRule }

            Item {
                x: 0; y: 28; width: parent.width; height: parent.height - 28
                clip: true
                Repeater {
                    model: 5
                    Rectangle {
                        x: 0; y: index * 19; width: parent.width; height: 19
                        color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                    }
                }
                Rectangle { x: 0; y: 0; width: parent.width; height: 0.5; color: root.hdrSubRule }
            }
        }
    }
}

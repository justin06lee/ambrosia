import QtQuick
import Ambrosia

// Grapher 3D Bounding Box inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×315 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool boundingBoxEnabled: false
    property color majorGridColor: "#1537ff"
    property color minorGridColor: "#1537ff"

    property string xWallMode: "No"
    property bool xWallBack: false
    property bool xWallFace: false
    property color xWallFaceColor: "#1537ff"
    property string xWallYGrid: "All"
    property string xWallZGrid: "None"

    property string yWallMode: "No"
    property bool yWallBack: false
    property bool yWallFace: false
    property color yWallFaceColor: "#1537ff"
    property string yWallZGrid: "None"
    property string yWallXGrid: "None"

    property string zWallMode: "No"
    property bool zWallBack: false
    property bool zWallFace: false
    property color zWallFaceColor: "#1537ff"
    property string zWallXGrid: "None"
    property string zWallYGrid: "None"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color wellRing: dark ? "#393838" : "#e6e6e6"

    implicitWidth: 300
    implicitHeight: 315

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled(bool value)
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color tc: root.chkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: parent.label
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                parent.checked = !parent.checked
                parent.toggled(parent.checked)
            }
        }
    }

    component SmallPopUp: Rectangle {
        property string currentText: ""
        property var items: []
        signal selected(string value)
        height: 20
        radius: 6
        color: ma.pressed ? root.popPressed : root.popFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: parent.currentText
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    var idx = parent.items.indexOf(parent.currentText)
                    var next = parent.items[(idx + 1) % parent.items.length]
                    parent.currentText = next
                    parent.selected(next)
                }
            }
        }
    }

    component ColorPill: Rectangle {
        property color swatch: "#1537ff"
        width: 40; height: 22; radius: 11
        color: root.wellRing

        Rectangle {
            x: 3; y: 3; width: 34; height: 16; radius: 8
            color: parent.swatch
            border.width: 1
            border.color: root.dark ? "#455cff" : "#000be3"
        }
    }

    // Header: Bounding Box + Grid Colors
    SmallCheck {
        x: 20; y: 6; width: 95
        label: "Bounding Box"
        checked: root.boundingBoxEnabled
        onToggled: function(v) { root.boundingBoxEnabled = v }
    }

    Text {
        x: 45.5; y: 30; width: 67; height: 14
        text: "Grid Colors:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    ColorPill { x: 118.5; y: 26; swatch: root.majorGridColor }
    ColorPill { x: 166.5; y: 26; swatch: root.minorGridColor }

    Rectangle { x: 8; y: 53.5; width: 284; height: 1; color: root.sepColor }

    // X Wall section
    Text { x: 18; y: 64; width: 42; height: 14; text: "X Wall"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallPopUp {
        x: 99; y: 61; width: 129
        currentText: root.xWallMode
        items: ["No", "Left", "Right", "Left & Right"]
        onSelected: function(v) { root.xWallMode = v }
    }
    SmallCheck { x: 236; y: 64; width: 48; label: "Back"; checked: root.xWallBack; onToggled: function(v) { root.xWallBack = v } }
    SmallCheck { x: 99; y: 91; width: 50; label: "Face:"; checked: root.xWallFace; onToggled: function(v) { root.xWallFace = v } }
    ColorPill { x: 153.5; y: 87; swatch: root.xWallFaceColor }
    Text { x: 32; y: 118; width: 42; height: 14; text: "Y-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 80; y: 115; width: 67.5; currentText: root.xWallYGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.xWallYGrid = v } }
    Text { x: 164.5; y: 118; width: 42; height: 14; text: "Z-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 212.5; y: 115; width: 67.5; currentText: root.xWallZGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.xWallZGrid = v } }

    Rectangle { x: 8; y: 140.5; width: 284; height: 1; color: root.sepColor }

    // Y Wall section
    Text { x: 18; y: 151; width: 42; height: 14; text: "Y Wall"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallPopUp {
        x: 99; y: 148; width: 129
        currentText: root.yWallMode
        items: ["No", "Front", "Back", "Front & Back"]
        onSelected: function(v) { root.yWallMode = v }
    }
    SmallCheck { x: 236; y: 151; width: 48; label: "Back"; checked: root.yWallBack; onToggled: function(v) { root.yWallBack = v } }
    SmallCheck { x: 99; y: 178; width: 50; label: "Face:"; checked: root.yWallFace; onToggled: function(v) { root.yWallFace = v } }
    ColorPill { x: 153.5; y: 174; swatch: root.yWallFaceColor }
    Text { x: 32; y: 205; width: 42; height: 14; text: "Z-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 80; y: 202; width: 67.5; currentText: root.yWallZGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.yWallZGrid = v } }
    Text { x: 164.5; y: 205; width: 42; height: 14; text: "X-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 212.5; y: 202; width: 67.5; currentText: root.yWallXGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.yWallXGrid = v } }

    Rectangle { x: 8; y: 227.5; width: 284; height: 1; color: root.sepColor }

    // Z Wall section
    Text { x: 18; y: 238; width: 42; height: 14; text: "Z Wall"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    SmallPopUp {
        x: 99; y: 235; width: 129
        currentText: root.zWallMode
        items: ["No", "Bottom", "Top", "Bottom & Top"]
        onSelected: function(v) { root.zWallMode = v }
    }
    SmallCheck { x: 236; y: 238; width: 48; label: "Back"; checked: root.zWallBack; onToggled: function(v) { root.zWallBack = v } }
    SmallCheck { x: 99; y: 265; width: 50; label: "Face:"; checked: root.zWallFace; onToggled: function(v) { root.zWallFace = v } }
    ColorPill { x: 153.5; y: 261; swatch: root.zWallFaceColor }
    Text { x: 32; y: 292; width: 42; height: 14; text: "X-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 80; y: 289; width: 67.5; currentText: root.zWallXGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.zWallXGrid = v } }
    Text { x: 164.5; y: 292; width: 42; height: 14; text: "Y-Grid:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    SmallPopUp { x: 212.5; y: 289; width: 67.5; currentText: root.zWallYGrid; items: ["None", "Main", "All"]; onSelected: function(v) { root.zWallYGrid = v } }
}

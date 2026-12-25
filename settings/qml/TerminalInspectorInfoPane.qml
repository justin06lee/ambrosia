// macOS 27.3 Terminal Inspector Info tab pane (TTInspector-Info_t0i0-279x505).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 279
    implicitHeight: 505

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string windowTitle: "Window Title"
    property string tabTitle: "Tab Title"
    property string columnsText: ""
    property string rowsText: ""
    property color backgroundColor: "#1537ff"
    property string directoryPath: ""
    property string documentPath: ""
    property string ttyValue: ""
    property string commandValue: ""
    property string shellValue: ""
    property string scriptValue: ""
    property var processes: []

    signal backgroundColorClicked()
    signal clearDirectoryRequested()
    signal clearDocumentRequested()
    signal processActionMenuRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component SecTitle: Text {
        x: 17
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    component FieldBox: Rectangle {
        id: fb
        property alias text: inp.text
        height: 24
        radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3a3a3a" : "#e0e0e0"

        TextInput {
            id: inp
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.isDark ? "#fafafa" : "#060606"
            selectByMouse: true
            clip: true
            renderType: Text.NativeRendering
        }
    }

    SecTitle { y: 6; text: "Title" }
    FieldBox { x: 16; y: 27; width: 247; text: root.windowTitle; onTextChanged: root.windowTitle = text }
    FieldBox { x: 16; y: 57; width: 247; text: root.tabTitle; onTextChanged: root.tabTitle = text }

    SecTitle { y: 96; text: "Window" }
    Text {
        x: 16; y: 118; width: 68; horizontalAlignment: Text.AlignRight
        text: "Columns:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    FieldBox { x: 90; y: 113; width: 52; text: root.columnsText; onTextChanged: root.columnsText = text }

    Text {
        x: 152; y: 118; width: 52; horizontalAlignment: Text.AlignRight
        text: "Rows:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    FieldBox { x: 210.5; y: 113; width: 52; text: root.rowsText; onTextChanged: root.rowsText = text }

    Text {
        x: 16; y: 147.5; width: 68; horizontalAlignment: Text.AlignRight
        text: "Background:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 91; y: 144; width: 28; height: 20; radius: 10
        color: root.isDark ? "#3d3d3d" : "#ebebeb"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2.5
            radius: 7.5
            color: root.backgroundColor
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.backgroundColorClicked()
        }
    }

    SecTitle { y: 180; text: "Locations" }
    component ClearDot: Canvas {
        id: cd
        width: 9; height: 9
        signal cleared()
        property bool dk: root.isDark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = dk ? "#9c9b9b" : "#7f7f7f"
            ctx.beginPath(); ctx.arc(4.5, 4.5, 4.5, 0, Math.PI * 2); ctx.fill()
            ctx.strokeStyle = dk ? "#1e1e1e" : "#ffffff"
            ctx.lineWidth = 1.1; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(2.8, 2.8); ctx.lineTo(6.2, 6.2)
            ctx.moveTo(6.2, 2.8); ctx.lineTo(2.8, 6.2)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: cd.cleared() }
    }

    Text {
        x: 10; y: 199.5; width: 64; horizontalAlignment: Text.AlignRight
        text: "Directory:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Text {
        x: 79; y: 199.5; width: 168; elide: Text.ElideMiddle
        text: root.directoryPath; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    ClearDot { x: 251; y: 202; onCleared: { root.directoryPath = ""; root.clearDirectoryRequested() } }

    Text {
        x: 10; y: 218.5; width: 64; horizontalAlignment: Text.AlignRight
        text: "Document:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Text {
        x: 79; y: 218.5; width: 168; elide: Text.ElideMiddle
        text: root.documentPath; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    ClearDot { x: 251; y: 221; onCleared: { root.documentPath = ""; root.clearDocumentRequested() } }

    SecTitle { y: 248; text: "Login" }
    Text { x: 10; y: 267.5; width: 64; horizontalAlignment: Text.AlignRight; text: "TTY:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    Text { x: 79; y: 267.5; width: 182; elide: Text.ElideRight; text: root.ttyValue; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }

    Text { x: 10; y: 286.5; width: 64; horizontalAlignment: Text.AlignRight; text: "Command:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    Text { x: 79; y: 286.5; width: 182; elide: Text.ElideRight; text: root.commandValue; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }

    Text { x: 10; y: 305.5; width: 64; horizontalAlignment: Text.AlignRight; text: "Shell:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    Text { x: 79; y: 305.5; width: 182; elide: Text.ElideRight; text: root.shellValue; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }

    Text { x: 10; y: 324.5; width: 64; horizontalAlignment: Text.AlignRight; text: "Script:"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }
    Text { x: 79; y: 324.5; width: 182; elide: Text.ElideRight; text: root.scriptValue; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering }

    SecTitle { y: 353.5; text: "Running Processes" }
    Rectangle {
        x: 209.5; y: 350; width: 52.5; height: 20; radius: 5
        color: root.isDark ? "#363636" : "#efefef"

        Canvas {
            id: procMenuIcon
            anchors.fill: parent
            property bool dk: root.isDark
            onDkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var fg = dk ? "#e0e0e0" : "#242424"
                ctx.strokeStyle = fg; ctx.fillStyle = fg
                ctx.lineWidth = 1.15
                ctx.beginPath(); ctx.arc(16.5, 10.0, 5.5, 0, Math.PI * 2); ctx.stroke()
                ctx.beginPath(); ctx.arc(13.8, 10.0, 0.85, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath(); ctx.arc(16.5, 10.0, 0.85, 0, Math.PI * 2); ctx.fill()
                ctx.beginPath(); ctx.arc(19.2, 10.0, 0.85, 0, Math.PI * 2); ctx.fill()
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(37.5, 8.5); ctx.lineTo(40.5, 11.5); ctx.lineTo(43.5, 8.5); ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.processActionMenuRequested()
        }
    }

    Rectangle {
        x: 17; y: 375; width: 245; height: 113
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text { x: 11; anchors.verticalCenter: parent.verticalCenter; text: "\u2022"; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#e1e1e1" : "#212121"; renderType: Text.NativeRendering }
            Rectangle { x: 22; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#424242" : "#e5e5e5" }
            Text { x: 28; anchors.verticalCenter: parent.verticalCenter; text: "Process"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#e1e1e1" : "#212121"; renderType: Text.NativeRendering }
            Rectangle { x: 161; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#424242" : "#e5e5e5" }
            Text { x: 192; anchors.verticalCenter: parent.verticalCenter; text: "ID"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 }); color: root.isDark ? "#e1e1e1" : "#212121"; renderType: Text.NativeRendering }
            Rectangle { x: 213; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#424242" : "#e5e5e5" }
        }

        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.isDark ? "#383838" : "#e5e5e5" }
        Rectangle { x: 1; y: 29; width: parent.width - 2; height: 0.5; color: root.isDark ? "#2e2e2e" : "#e5e5e5" }

        Item {
            x: 1; y: 29.5; width: parent.width - 2; height: parent.height - 30.5
            clip: true

            Repeater {
                model: 5
                Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : (18.5 + (index - 1) * 19)
                    width: parent.width
                    height: index === 0 ? 18.5 : 19
                    color: (index % 2 === 0)
                           ? (root.isDark ? "#1e1e1e" : "#ffffff")
                           : (root.isDark ? "#2d2d2d" : "#f4f5f5")
                }
            }
        }
    }
}

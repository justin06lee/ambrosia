// macOS 27.3 Grapher 3D View Angles panel (ViewAngles-win-214x246).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 214
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var presets: []
    property int selectedIndex: -1
    property string dxText: ""
    property string dyText: ""
    property string dzText: ""
    property string phiText: ""
    property string thetaText: ""
    property string psiText: ""
    property string zoomText: ""
    signal newClicked()
    signal modifyClicked()
    signal renameClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    // Presets list box
    Rectangle {
        x: 5
        y: 5
        width: 204
        height: 103
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.presets
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.variableAxes: ({ opsz: 11 })
                    color: index === root.selectedIndex ? "#ffffff" : (root.dark ? "#fbfbfb" : "#050505")
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // New / Modify / Rename row
    Rectangle {
        x: 5
        y: 115
        width: 62.5
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "New"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.newClicked()
        }
    }

    Rectangle {
        x: 75.5
        y: 115
        width: 63
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Modify"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.modifyClicked()
        }
    }

    Rectangle {
        x: 146.5
        y: 115
        width: 62.5
        height: 20
        radius: 5
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Rename"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#dfdfdf" : "#232323"
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.renameClicked()
        }
    }

    // Hairline divider
    Rectangle {
        x: 5
        y: 141.5
        width: 204
        height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }

    // Left stacked fields (Δx, Δy, Δz)
    Text {
        x: 0; y: 153; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394x:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 29; y: 148; width: 72.5; height: 23; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dxText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.dxText = text
        }
    }

    Text {
        x: 0; y: 175; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394y:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 29; y: 170; width: 72.5; height: 23; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dyText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.dyText = text
        }
    }

    Text {
        x: 0; y: 197; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394z:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 29; y: 192; width: 72.5; height: 24; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dzText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.dzText = text
        }
    }

    // Right stacked fields (φ, θ, ψ)
    Text {
        x: 103; y: 153; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03c6:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 132; y: 148; width: 77; height: 23; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.phiText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.phiText = text
        }
    }

    Text {
        x: 103; y: 175; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03b8:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 132; y: 170; width: 77; height: 23; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.thetaText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.thetaText = text
        }
    }

    Text {
        x: 103; y: 197; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03c8:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 132; y: 192; width: 77; height: 24; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.psiText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.psiText = text
        }
    }

    // Stacked NSTextField overlap seams (2pt overlap at y=170 and y=192)
    Rectangle { x: 35; y: 170; width: 60.5; height: 1; color: root.dark ? "#2c2c2c" : "#d9d9d9" }
    Rectangle { x: 35; y: 171; width: 60.5; height: 1; color: root.dark ? "#171717" : "#fefefe" }
    Rectangle { x: 35; y: 192; width: 60.5; height: 1; color: root.dark ? "#2c2c2c" : "#d9d9d9" }
    Rectangle { x: 35; y: 193; width: 60.5; height: 1; color: root.dark ? "#171717" : "#fefefe" }
    Rectangle { x: 138; y: 170; width: 65; height: 1; color: root.dark ? "#2c2c2c" : "#d9d9d9" }
    Rectangle { x: 138; y: 171; width: 65; height: 1; color: root.dark ? "#171717" : "#fefefe" }
    Rectangle { x: 138; y: 192; width: 65; height: 1; color: root.dark ? "#2c2c2c" : "#d9d9d9" }
    Rectangle { x: 138; y: 193; width: 65; height: 1; color: root.dark ? "#171717" : "#fefefe" }

    // Bottom Zoom row
    Text {
        x: 40; y: 223; width: 54; horizontalAlignment: Text.AlignRight
        text: "Zoom:"
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 100.5; y: 218; width: 55; height: 24; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.zoomText
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#fafafa" : "#060606"; renderType: Text.NativeRendering
            onTextEdited: root.zoomText = text
        }
    }
}

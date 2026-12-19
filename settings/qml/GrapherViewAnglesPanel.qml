// macOS 26 Grapher 3D View Angles panel (ViewAngles-win-214x246).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 214
    implicitHeight: 246

    property bool isDark: Theme.dark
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
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    // Presets list box
    Rectangle {
        x: 5
        y: 5
        width: 204
        height: 103
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.presets
            delegate: Rectangle {
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex ? "#0064e1" : "transparent"
                Text {
                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : (root.isDark ? "#fafafa" : "#060606")
                    renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "New"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Modify"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Rename"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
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
        color: root.isDark ? "#393939" : "#dddddd"
    }

    // Left stacked fields (Δx, Δy, Δz)
    Text {
        x: 0; y: 153; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394x:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 29; y: 148; width: 72.5; height: 23; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dxText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.dxText = text
        }
    }

    Text {
        x: 0; y: 175; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394y:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 29; y: 170; width: 72.5; height: 23; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dyText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.dyText = text
        }
    }

    Text {
        x: 0; y: 197; width: 24; horizontalAlignment: Text.AlignRight
        text: "\u0394z:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 29; y: 192; width: 72.5; height: 24; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.dzText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.dzText = text
        }
    }

    // Right stacked fields (φ, θ, ψ)
    Text {
        x: 103; y: 153; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03c6:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 132; y: 148; width: 77; height: 23; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.phiText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.phiText = text
        }
    }

    Text {
        x: 103; y: 175; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03b8:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 132; y: 170; width: 77; height: 23; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.thetaText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.thetaText = text
        }
    }

    Text {
        x: 103; y: 197; width: 23; horizontalAlignment: Text.AlignRight
        text: "\u03c8:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 132; y: 192; width: 77; height: 24; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.psiText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.psiText = text
        }
    }

    // Bottom Zoom row
    Text {
        x: 40; y: 223; width: 54; horizontalAlignment: Text.AlignRight
        text: "Zoom:"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.isDark ? "#fafafa" : "#060606"; renderType: Text.QtRendering
    }
    Rectangle {
        x: 100.5; y: 218; width: 55; height: 24; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter; text: root.zoomText
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.isDark ? "#fafafa" : "#060606"
            onTextEdited: root.zoomText = text
        }
    }
}

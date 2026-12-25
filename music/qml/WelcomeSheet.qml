import QtQuick
import Ambrosia

// Music Welcome / What's New window content view, pixel-matched to
// macOS 27.3 Music's WelcomeWindowController.nib (586×534 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 586
    implicitHeight: 534
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string iconSource: ""
    property string title: "<<< DO NOT LOCALIZE >>>"
    property string subtitle: "<<< DO NOT LOCALIZE >>>"
    property string buttonLabel: "<<< DO NOT LOCALIZE >>>"
    property var features: []

    signal continueClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    Image {
        x: 68; y: 48; width: 85; height: 85
        visible: root.iconSource.length > 0
        source: root.iconSource
        fillMode: Image.PreserveAspectFit
    }

    Text {
        x: 68; y: 141; width: 450; height: 31
        text: root.title
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 26
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 26 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 68; y: 180; width: 450; height: 16
        text: root.subtitle
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Column {
        x: 68; y: 232; width: 450; spacing: 14
        Repeater {
            model: root.features
            delegate: Row {
                required property var modelData
                width: 450; spacing: 12
                Column {
                    width: 450; spacing: 2
                    Text { text: modelData.title || ""; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
                    Text { text: modelData.body || ""; width: 450; wrapMode: Text.WordWrap; color: root.dark ? "#b0b0b0" : "#555555"; font.family: Theme.uiFont; font.pixelSize: 12; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering }
                }
            }
        }
    }

    // Full-width pill Continue button (x=68, y=470, w=450, h=28, r=14)
    Rectangle {
        x: 68; y: 470; width: 450; height: 28; radius: 14
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.continueClicked()
        }
    }
}

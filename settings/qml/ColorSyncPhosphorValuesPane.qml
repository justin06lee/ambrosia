// macOS 27.3 Golden Gate ColorSync Utility NDIN Phosphor Values tab pane (NdinTag-PhosphorValues_t0i0-510x340).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 510
    implicitHeight: 340

    property bool isDark: Theme.dark
    property string redX: "1.000"
    property string redY: "2.000"
    property string greenX: "3.000"
    property string greenY: "4.000"
    property string blueX: "5.000"
    property string blueY: "6.000"
    property string whiteX: "7.000"
    property string whiteY: "8.000"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    component ChannelGroup: Item {
        property string name: ""
        property string xVal: ""
        property string yVal: ""
        width: 510; height: 42

        Text {
            x: 340; y: 0; width: 82.5
            horizontalAlignment: Text.AlignRight
            text: parent.name
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Text {
            x: 428; y: 0; width: 19.5
            horizontalAlignment: Text.AlignRight
            text: "x:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Text {
            x: 454.5; y: 0; width: 45
            text: parent.xVal
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Text {
            x: 428; y: 22; width: 19.5
            horizontalAlignment: Text.AlignRight
            text: "y:"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }

        Text {
            x: 454.5; y: 22; width: 45
            text: parent.yVal
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
        }
    }

    ChannelGroup { y: 20; name: "Red"; xVal: root.redX; yVal: root.redY }
    ChannelGroup { y: 86; name: "Green"; xVal: root.greenX; yVal: root.greenY }
    ChannelGroup { y: 152; name: "Blue"; xVal: root.blueX; yVal: root.blueY }
    ChannelGroup { y: 218; name: "White"; xVal: root.whiteX; yVal: root.whiteY }
}

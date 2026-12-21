// macOS 27.3 Golden Gate Look Up No Results Found popover pane — pixel-matched to
// LookupViewService_LookupViewService_NoResults-view-222x136 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 222
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal searchWebClicked()
    signal configureDictionariesClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color headingColor: dark ? "#d2d2d2" : "#404040"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 182
        height: 16
        text: "No Results Found"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.headingColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Search The Web… button (44,56 134x24, r: 6)
    Rectangle {
        x: 44
        y: 56
        width: 134
        height: 24
        radius: 6
        color: webMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Search The Web…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: webMa
            anchors.fill: parent
            onClicked: root.searchWebClicked()
        }
    }

    // Configure Dictionaries button (31.5,92 159x24, r: 6)
    Rectangle {
        x: 31.5
        y: 92
        width: 159
        height: 24
        radius: 6
        color: cfgMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Configure Dictionaries"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cfgMa
            anchors.fill: parent
            onClicked: root.configureDictionariesClicked()
        }
    }
}

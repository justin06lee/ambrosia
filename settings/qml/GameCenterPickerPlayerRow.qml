import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKDashboardPickerPlayerCell_OSX.nib (400x62).
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Do not localize"
    property string subtitleText: "Do not localize"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 78; y: 11; width: 300; height: 20.5
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 17
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 78; y: 34.5; width: 300; height: 16
        text: root.subtitleText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 60.5; width: 360; height: 1
        color: root.sepColor
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

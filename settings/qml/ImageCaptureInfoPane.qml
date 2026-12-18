// ImageCaptureInfoPane.qml — Image Capture device diagnostics log and action bar pane
// Nib: ImageKit.framework/IKICInfoView-view-480x220 (480x220)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 220
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string deviceTitle: ""
    property string infoLog: ""

    signal saveClicked()
    signal refreshClicked()

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color logBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle { x: 0; y: 0; width: 480; height: 48; color: root.windowBg }
    Rectangle { x: 0; y: 48; width: 480; height: 172; color: root.logBg }

    Text {
        x: 20; y: 23
        text: root.deviceTitle
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }

    Rectangle {
        x: 346; y: 20; width: 45.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.saveClicked() }
    }

    Rectangle {
        x: 399.5; y: 20; width: 60.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Refresh"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.refreshClicked() }
    }
}

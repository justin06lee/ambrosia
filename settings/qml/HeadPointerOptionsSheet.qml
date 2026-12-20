import QtQuick
import Ambrosia

// Accessibility Head Pointer Options sheet (UAPHeadMouseToggleView-win-550x508, 550x508pt).
// Measured against macOS 27.3 UniversalAccess UAPHeadMouseToggleView in Dark and Light modes.
Item {
    id: root
    implicitWidth: 550
    implicitHeight: 508
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal cameraOptionsRequested()
    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#464545" : "#dfdfdf"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component HeadBtn: Rectangle {
        id: hb
        property string label: ""
        signal clicked()
        y: 464
        height: 24
        radius: 6
        color: hbMa.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: hb.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            id: hbMa
            anchors.fill: parent
            onClicked: hb.clicked()
        }
    }

    HeadBtn { x: 20; width: 132.5; label: "Camera Options…"; onClicked: root.cameraOptionsRequested() }
    HeadBtn { x: 386; width: 66; label: "Cancel"; onClicked: root.cancelled() }
    HeadBtn { x: 464; width: 66; label: "OK"; onClicked: root.accepted() }
}

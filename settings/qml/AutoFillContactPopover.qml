// Safari AutoFill Contact Popover (macOS 26 SafeAutoFillChoicesPopover-view-290x212)
// 290x156 pt contact AutoFill confirmation popover (cropped to opaque bounds):
// Contact Name heading with Cancel and AutoFill action buttons.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 156
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string contactName: "Contact Name"

    signal cancelClicked()
    signal autoFillClicked()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnColor: dark ? "#303030" : "#e3e3e3"
    readonly property color titleColor: dark ? "#fafafa" : "#060606"
    readonly property color btnFgColor: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 92.5
        y: 38.5
        text: root.contactName
        color: root.titleColor
        font.family: Theme.uiFont
        font.pixelSize: 22
        font.weight: Font.Normal
    }

    // Cancel button (x=122, y=112, w=69, h=24, r=5)
    Rectangle {
        x: 122; y: 112; width: 69; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // AutoFill button (x=201, y=112, w=69, h=24, r=5)
    Rectangle {
        x: 201; y: 112; width: 69; height: 24; radius: 5
        color: root.btnColor
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "AutoFill"
            color: root.btnFgColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.autoFillClicked()
        }
    }
}

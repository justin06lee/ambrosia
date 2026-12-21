import QtQuick
import Ambrosia

// Photos Photo Picker top accessory bar, pixel-matched to macOS 27.3's
// IPXPhotoPickerAccessoryViewController.nib (907×32 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: false
    property string title: "<Title string>"
    property int activeTab: 0
    property string cancelLabel: "Cancel"
    property string continueLabel: "Continue"

    signal cancelled()
    signal continued()

    implicitWidth: 907
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#303030"
    readonly property color inkMuted: dark ? "#9a9a9a" : "#6b6b6b"
    readonly property color tabActiveFill: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color primaryFill: activeControls ? "#017aff" : btnFill
    readonly property color primaryInk: activeControls ? "#ffffff" : inkPrimary

    readonly property var tabSpec: [
        { label: "All Items", x: 8, w: 73 },
        { label: "Favorites", x: 89, w: 75.5 },
        { label: "Selected", x: 172.5, w: 74 }
    ]

    Repeater {
        model: root.tabSpec
        Rectangle {
            x: modelData.x
            y: 4
            width: modelData.w
            height: 24
            radius: 6
            color: index === root.activeTab ? root.tabActiveFill : "transparent"

            Text {
                anchors.centerIn: parent
                text: modelData.label
                color: index === root.activeTab ? root.inkPrimary : root.inkMuted
                font.family: Theme.uiFont
                font.pixelSize: 12
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.activeTab = index
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8.5
        text: root.title
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 746.5
        y: 4
        width: 66
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 820.5
        y: 4
        width: 78.5
        height: 24
        radius: 7
        color: root.primaryFill

        Text {
            anchors.centerIn: parent
            text: root.continueLabel
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}

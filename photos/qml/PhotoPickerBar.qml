import QtQuick
import Ambrosia

// Photos Photo Picker top accessory bar, pixel-matched to macOS 27.3's
// IPXPhotoPickerAccessoryViewController.nib (907×32 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool activeControls: true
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

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#262626"
    readonly property color inkTitle: dark ? "#fbfbfb" : "#050505"
    readonly property color inkMuted: dark ? "#9a9a9a" : "#7e7e7e"
    readonly property color tabActiveFill: dark ? "#474646" : "#e5e5e5"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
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
                anchors.verticalCenterOffset: 0.5
                text: modelData.label
                color: index === root.activeTab ? root.inkTitle : root.inkMuted
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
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
        y: 9
        text: root.title
        textFormat: Text.PlainText
        color: root.inkTitle
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 12 })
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
            anchors.verticalCenterOffset: 0.5
            text: root.cancelLabel
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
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
            anchors.verticalCenterOffset: 0.5
            text: root.continueLabel
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}

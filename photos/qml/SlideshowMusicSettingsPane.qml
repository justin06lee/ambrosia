import QtQuick
import Ambrosia

// Photos Slideshow Settings Music sidebar pane, pixel-matched to macOS 27.3 Photos'
// IPXSlideshowSettingsMusicViewController.nib (239×719 pt).
Rectangle {
    id: root

    implicitWidth: 239
    implicitHeight: 719
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var selectedTracks: []
    property var libraryTracks: []
    property bool libraryExpanded: true

    signal toggleLibraryClicked()
    signal trackRemoved(int index)
    signal trackAdded(int index)

    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    // SELECTED MUSIC heading (x=24, y=78.5, h=16)
    Text {
        x: 24; y: 78.5; width: 191; height: 16
        text: "SELECTED MUSIC"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Selected tracks list (x=22, y=104, w=195, h=236)
    ListView {
        x: 22; y: 104; width: 195; height: 236
        clip: true
        model: root.selectedTracks
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: ListView.view.width; height: 28; color: "transparent"
            Text {
                x: 4; anchors.verticalCenter: parent.verticalCenter
                text: modelData.title || ""
                color: root.headingInk
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                elide: Text.ElideRight; width: parent.width - 8
            }
        }
    }

    // MUSIC LIBRARY heading (x=24, y=377.5, h=17) + toggle pill (x=188, y=371, 29×23.5, r=6)
    Text {
        x: 24; y: 377.5; width: 158; height: 17
        text: "MUSIC LIBRARY"
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 188; y: 371; width: 29; height: 23.5; radius: 6
        color: root.btnFill

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.libraryExpanded = !root.libraryExpanded;
                root.toggleLibraryClicked();
            }
        }
    }

    // Music library list (x=22, y=405, w=195, h=255)
    ListView {
        x: 22; y: 405; width: 195; height: 255
        visible: root.libraryExpanded
        clip: true
        model: root.libraryTracks
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: ListView.view.width; height: 28; color: "transparent"
            Text {
                x: 4; anchors.verticalCenter: parent.verticalCenter
                text: modelData.title || ""
                color: root.headingInk
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                elide: Text.ElideRight; width: parent.width - 8
            }
            MouseArea { anchors.fill: parent; onClicked: root.trackAdded(index) }
        }
    }
}

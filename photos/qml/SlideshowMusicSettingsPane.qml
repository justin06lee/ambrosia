import QtQuick
import Ambrosia

// Photos Slideshow Settings Music sidebar pane, pixel-matched to macOS 27.3 Photos'
// IPXSlideshowSettingsMusicViewController.nib (239×719 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 239
    implicitHeight: 719
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool hosted: false
    property var selectedTracks: []
    property var libraryTracks: []
    property bool libraryExpanded: true
    property alias libraryContent: librarySlot.data

    signal toggleLibraryClicked()
    signal trackRemoved(int index)
    signal trackAdded(int index)

    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    // SELECTED MUSIC heading (x=24, y=78.5, h=16)
    Text {
        anchors.left: parent.left; anchors.leftMargin: 24; y: 78.5; width: 191; height: 16
        text: qsTr("SELECTED MUSIC")
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    // Selected tracks list (x=22, y=104, w=195, h=236)
    ListView {
        anchors.left: parent.left; anchors.leftMargin: 22; y: 104; width: 195; height: 236
        clip: true
        model: root.selectedTracks
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: ListView.view.width; height: 28; color: "transparent"
            Text {
                anchors.left: parent.left; anchors.leftMargin: 4
                anchors.right: parent.right; anchors.rightMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.title || ""
                textFormat: Text.PlainText
                color: root.headingInk
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                elide: Text.ElideRight
            }
            Rectangle {
                objectName: "slideshowRemoveTrack_" + index
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                width: 18; height: 18; radius: 9
                color: rmTrackMa.containsMouse ? root.btnFill : "transparent"
                Text {
                    anchors.centerIn: parent
                    text: "\u00D7"
                    color: root.headingInk
                    font.family: Theme.uiFont; font.pixelSize: 12
                    font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                }
                MouseArea {
                    id: rmTrackMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.trackRemoved(index)
                }
            }
        }
    }

    // MUSIC LIBRARY heading (x=24, y=377.5, h=17) + toggle pill (x=188, y=371, 29×23.5, r=6)
    Text {
        anchors.left: parent.left; anchors.leftMargin: 24; y: 377.5; width: 158; height: 17
        text: qsTr("MUSIC LIBRARY")
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 188; y: 371; width: 29; height: 23.5; radius: 6
        color: root.btnFill

        MouseArea {
            objectName: "slideshowMusicToggleBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.hosted)
                    root.libraryExpanded = !root.libraryExpanded;
                root.toggleLibraryClicked();
            }
        }
    }

    // Optional embedded MusicPickerPane slot when hosted inside PhotosWindow
    Item {
        id: librarySlot
        anchors.left: parent.left; anchors.right: parent.right; y: 405; height: Math.max(0, root.height - 405)
        visible: root.libraryExpanded && children.length > 0
        clip: true
    }

    // Music library list (x=22, y=405, w=195, h=255)
    ListView {
        anchors.left: parent.left; anchors.leftMargin: 22; y: 405; width: 195; height: Math.max(0, root.height - 464)
        visible: root.libraryExpanded && librarySlot.children.length === 0
        clip: true
        model: root.libraryTracks
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: ListView.view.width; height: 28; color: "transparent"
            Text {
                anchors.left: parent.left; anchors.leftMargin: 4
                anchors.right: parent.right; anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.title || ""
                textFormat: Text.PlainText
                color: root.headingInk
                font.family: Theme.uiFont; font.pixelSize: 12
                font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                elide: Text.ElideRight
            }
            MouseArea { anchors.fill: parent; onClicked: root.trackAdded(index) }
        }
    }
}

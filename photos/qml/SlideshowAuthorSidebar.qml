import QtQuick
import Ambrosia

// Photos Slideshow Basic Author inspector sidebar (Themes / Music + Play Slideshow),
// pixel-matched to macOS 27.3 Photos' IPXSlideshowBasicAuthorViewController.nib (239×433 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 239
    implicitHeight: 433
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool hosted: false
    property int activeTab: 0 // 0 = Themes, 1 = Music
    property string playLabel: "Play Slideshow"
    property alias bodyContent: bodyArea.data

    signal tabChanged(int index)
    signal playClicked()

    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color sepBotTop: dark ? "#494949" : "#dcdcdc"
    readonly property color bodyBg: dark ? "#282828" : "#f0f0f0"
    readonly property color segTrack: dark ? "#3b3a3a" : "#efefef"
    readonly property color segActive: activeControls
        ? "#017aff"
        : (dark ? "#4f4d4d" : "#cdcdcd")
    readonly property color segActiveInk: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")
    readonly property color segInactiveInk: dark ? "#e5e5e5" : "#262626"

    // Segmented control "Themes | Music" (x=23, y=8, w=196, h=24, r=7)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 23; y: 8; width: 196; height: 24; radius: 7
        color: root.segTrack

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: root.activeTab === 0 ? 0 : 98
            y: 0; width: 98; height: 24; radius: 7
            color: root.segActive
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: [qsTr("Themes"), qsTr("Music")]
                delegate: Item {
                    required property string modelData
                    required property int index
                    width: 98; height: 24

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 0.5
                        text: modelData
                        color: root.activeTab === index ? root.segActiveInk : root.segInactiveInk
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        font.weight: (root.activeTab === index && root.activeControls) ? Font.Medium : Font.Normal
                        font.variableAxes: ({ "opsz": 13 })
                        renderType: Text.NativeRendering
                    }

                    MouseArea {
                        objectName: "slideshowTab_" + index
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.hosted)
                                root.activeTab = index;
                            root.tabChanged(index);
                        }
                    }
                }
            }
        }
    }

    // Top separator (y=39.5, 1 pt)
    Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: 39.5; height: 1; color: root.sepColor }

    // Middle visual-effect inspector body (y=41..388.5, h=347.5)
    Rectangle {
        id: bodyArea
        anchors.left: parent.left; anchors.right: parent.right; y: 41; height: root.height - 85.5
        color: root.bodyBg
        clip: true
    }

    // Bottom separator (y=388.5: 0.5pt seam + 0.5pt rule)
    Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: root.height - 44.5; height: 0.5; color: root.sepBotTop }
    Rectangle { anchors.left: parent.left; anchors.right: parent.right; y: root.height - 44.0; height: 0.5; color: root.sepColor }

    // "Play Slideshow" button (x=22, y=400, w=195, h=24, r=7)
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 22; anchors.right: parent.right; anchors.rightMargin: 22; y: root.height - 33; height: 24; radius: 7
        color: root.activeControls ? "#017aff" : root.segTrack

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.playLabel
            color: root.activeControls ? "#ffffff" : root.segInactiveInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "slideshowPlayBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.playClicked()
        }
    }
}

import QtQuick
import Ambrosia

// Photos Slideshow Duration inspector pane (195x159 pt, measured offscreen
// from macOS 27.3 Photos.app IPXSlideshowSettingsAdvancedViewController.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool hosted: false
    property bool fitToMusic: true
    property real customDuration: 0.5
    property bool activeControls: true
    property bool matchNib: false

    signal fitToMusicRequested(bool fit)
    signal customDurationRequested(real value)

    implicitWidth: 195
    implicitHeight: 159

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e3e3e3" : "#343434"
    readonly property color trackBg: dark ? "#3f3e3e" : "#f4f4f4"
    readonly property color trackFill: activeControls ? "#017aff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color ctrlOn: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color ctrlOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color ctrlDot: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground
        clip: true

        Text {
            anchors.left: parent.left; anchors.leftMargin: 2; y: 0.5
            text: qsTr("DURATION")
            color: root.matchNib ? "#000000" : root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.variableAxes: ({ "opsz": 10 })
            renderType: Text.NativeRendering
        }

        // Fit to Music radio
        Item {
            anchors.left: parent.left; anchors.leftMargin: 2; y: 36; width: 160; height: 16
            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 8
                color: root.fitToMusic ? root.ctrlOn : root.ctrlOff
                Rectangle {
                    visible: root.fitToMusic
                    anchors.centerIn: parent
                    width: 5.5; height: 5.5; radius: 2.75
                    color: root.ctrlDot
                }
            }
            Text { anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; verticalAlignment: Text.AlignVCenter; text: qsTr("Fit to Music"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea {
                objectName: "slideshowFitToMusicRadio"
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.hosted)
                        root.fitToMusic = true;
                    root.fitToMusicRequested(true);
                }
            }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 21; y: 56.5; width: 170
            wrapMode: Text.WordWrap
            text: qsTr("Slideshow will play for as long as the music plays.")
            color: root.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            renderType: Text.NativeRendering
        }

        // Custom radio
        Item {
            anchors.left: parent.left; anchors.leftMargin: 2; y: 105; width: 120; height: 16
            Rectangle {
                anchors.left: parent.left
                width: 16; height: 16; radius: 8
                color: !root.fitToMusic ? root.ctrlOn : root.ctrlOff
                Rectangle {
                    visible: !root.fitToMusic
                    anchors.centerIn: parent
                    width: 5.5; height: 5.5; radius: 2.75
                    color: root.ctrlDot
                }
            }
            Text { anchors.left: parent.left; anchors.leftMargin: 22; y: 0.5; height: 16; verticalAlignment: Text.AlignVCenter; text: qsTr("Custom"); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            MouseArea {
                objectName: "slideshowCustomDurationRadio"
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!root.hosted)
                        root.fitToMusic = false;
                    root.fitToMusicRequested(false);
                }
            }
        }

        // Custom slider (macOS 27.3 settled layout: x=80.5..187.5, w=107, physical LTR Fast -> Slow)
        Item {
            anchors.left: parent.left; anchors.leftMargin: 78; y: 120; width: 112; height: 36

            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true

                Rectangle {
                    anchors.left: parent.left; anchors.leftMargin: 2.5; y: 11; width: 107; height: 4; radius: 2
                    color: root.trackBg
                    Rectangle {
                        anchors.left: parent.left; y: 0; width: Math.round(root.customDuration * 89) + 9; height: 4; radius: 2
                        color: root.trackFill
                    }
                }
                Rectangle {
                    x: Math.round(2.5 + root.customDuration * 89); y: 6; width: 18; height: 14; radius: 7
                    color: "#ffffff"
                    border.width: root.dark ? 0 : 0.5
                    border.color: "#f0f0f0"
                }
                MouseArea {
                    objectName: "slideshowDurationSlider"
                    anchors.left: parent.left; y: 0; width: 112; height: 24
                    cursorShape: Qt.PointingHandCursor
                    function updateFromX(mx) {
                        const v = Math.max(0, Math.min(1, (mx - 11.5) / 89));
                        if (!root.hosted) {
                            root.fitToMusic = false;
                            root.customDuration = v;
                        }
                        root.fitToMusicRequested(false);
                        root.customDurationRequested(v);
                    }
                    onPressed: (mouse) => updateFromX(mouse.x)
                    onPositionChanged: (mouse) => { if (pressed) updateFromX(mouse.x); }
                }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 2.5; y: 20.5
                    text: qsTr("Fast")
                    color: root.headingInk
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.variableAxes: ({ "opsz": 10 })
                    renderType: Text.NativeRendering
                }

                Text {
                    anchors.left: parent.left; anchors.leftMargin: 87; y: 20.5
                    text: qsTr("Slow")
                    color: root.headingInk
                    font.family: Theme.uiFont
                    font.pixelSize: 10
                    font.variableAxes: ({ "opsz": 10 })
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}

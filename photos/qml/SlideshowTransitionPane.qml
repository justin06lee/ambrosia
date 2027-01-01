import QtQuick
import Ambrosia

// Photos Slideshow Transition inspector pane (195x178 pt, measured offscreen
// from macOS 27.3 Photos.app IPXSlideshowSettingsAdvancedViewController.nib).
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool hosted: false
    property bool transitionEnabled: true
    property string transitionName: hosted ? "Dissolve" : "Item 1"
    property var transitionChoices: [
        { key: "Dissolve", label: qsTr("Dissolve") },
        { key: "Slide", label: qsTr("Slide") },
        { key: "Push", label: qsTr("Push") },
        { key: "Fade", label: qsTr("Fade") },
    ]
    function transitionLabel(name) {
        const s = typeof name === "object" && name ? String(name.label ?? name.key ?? "") : String(name ?? "");
        if (s === "Dissolve") return qsTr("Dissolve");
        if (s === "Slide") return qsTr("Slide");
        if (s === "Push") return qsTr("Push");
        if (s === "Fade") return qsTr("Fade");
        return s;
    }
    function transitionKey(item) {
        return (typeof item === "object" && item) ? String(item.key ?? item.label ?? "") : String(item ?? "");
    }
    property bool menuOpen: false
    property real speedValue: 0.14
    property int directionIndex: 1 // 0=U, 1=D, 2=L, 3=R
    property bool activeControls: true

    signal transitionEnabledRequested(bool enabled)
    signal transitionNameRequested(string name)
    signal speedValueRequested(real speed)
    signal directionIndexRequested(int index)

    implicitWidth: 195
    implicitHeight: 178

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ink: dark ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color segSelBg: activeControls ? "#017aff" : (dark ? "#4f4d4d" : "#cdcdcd")
    readonly property color segSelInk: activeControls ? "#ffffff" : ink
    readonly property color segDiv: dark ? "#646363" : "#b4b4b4"
    readonly property color trackBg: dark ? "#3f3e3e" : "#f4f4f4"
    readonly property color trackFill: activeControls ? "#017aff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color tickBg: dark ? "#5a5959" : "#e5e5e5"
    readonly property color chkOn: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color chkOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color chkGlyph: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.ground

        // Transition checkbox (0, 16)
        Rectangle {
            anchors.left: parent.left; y: 16; width: 16; height: 16; radius: 4.5
            color: root.transitionEnabled ? root.chkOn : root.chkOff
            Canvas {
                visible: root.transitionEnabled; anchors.fill: parent
                property color g: root.chkGlyph; onGChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = g; c.lineWidth = 1.9; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath(); c.moveTo(4.0, 8.5); c.lineTo(6.8, 11.4); c.lineTo(12.2, 4.8); c.stroke();
                }
            }
            MouseArea {
                objectName: "slideshowTransitionCheck"
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const next = !root.transitionEnabled;
                    if (!root.hosted)
                        root.transitionEnabled = next;
                    root.transitionEnabledRequested(next);
                }
            }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 17.5; y: 18; width: 61; horizontalAlignment: Text.AlignRight; elide: Text.ElideRight; text: qsTr("Transition:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }

        // Transition popup (84, 14.5, 108x24, r=7)
        Rectangle {
            id: transitionPopup
            objectName: "slideshowTransitionPopup"
            anchors.left: parent.left; anchors.leftMargin: 84; y: 14.5; width: 108; height: 24; radius: 7; color: root.btnBg
            opacity: root.transitionEnabled ? 1.0 : 0.45
            Text { anchors.left: parent.left; anchors.leftMargin: 12; anchors.right: parent.right; anchors.rightMargin: 18; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5; text: root.transitionLabel(root.transitionName); color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
            Canvas {
                anchors.right: parent.right; anchors.rightMargin: 8; y: 4.5; width: 12; height: 15
                property color s: root.ink; onSChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"); if (!c) return; c.clearRect(0, 0, width, height);
                    c.strokeStyle = s; c.lineWidth = 1.45; c.lineCap = "round"; c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.8, 6.0); c.lineTo(6.0, 2.8); c.lineTo(9.2, 6.0);
                    c.moveTo(2.8, 9.4); c.lineTo(6.0, 12.6); c.lineTo(9.2, 9.4);
                    c.stroke();
                }
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.transitionEnabled
                cursorShape: Qt.PointingHandCursor
                onClicked: root.menuOpen = !root.menuOpen
            }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 2; y: 49.5; width: 76.5; horizontalAlignment: Text.AlignRight; text: qsTr("Speed:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }

        // Tick slider + Fast/Slow labels (84, 49, 108x34) — keep slider track & Fast..Slow physically LTR
        Item {
            anchors.left: parent.left; anchors.leftMargin: 84; y: 49; width: 108; height: 34
            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                Item {
                    anchors.left: parent.left; y: 0; width: 108; height: 20
                    Rectangle {
                        anchors.left: parent.left; y: 8; width: 108; height: 4; radius: 2
                        color: root.dark ? root.trackBg : "transparent"
                        Rectangle {
                            anchors.left: parent.left; y: 0; width: Math.round(root.speedValue * 98) + 4; height: 4; radius: 2
                            color: root.trackFill
                        }
                    }
                    Repeater {
                        model: 5
                        delegate: Rectangle {
                            required property int index
                            visible: root.dark
                            anchors.left: parent.left; anchors.leftMargin: 4 + index * 24.5; y: 14.5
                            width: 2; height: 2; radius: 1
                            color: root.tickBg
                        }
                    }
                    Rectangle {
                        anchors.left: parent.left; anchors.leftMargin: Math.round(root.speedValue * 98) - 2; y: 1
                        width: 10; height: 17.5; radius: 5
                        color: "#ffffff"
                        border.width: root.dark ? 0 : 0.5
                        border.color: "#f4f4f4"
                    }
                    MouseArea {
                        objectName: "slideshowSpeedSlider"
                        anchors.fill: parent
                        enabled: root.transitionEnabled
                        cursorShape: Qt.PointingHandCursor
                        function updateFromX(mx) {
                            const v = Math.max(0, Math.min(1, mx / 98));
                            if (!root.hosted)
                                root.speedValue = v;
                            root.speedValueRequested(v);
                        }
                        onPressed: (mouse) => updateFromX(mouse.x)
                        onPositionChanged: (mouse) => { if (pressed) updateFromX(mouse.x); }
                    }
                }
                Text { anchors.left: parent.left; y: 19.5; text: qsTr("Fast"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering }
                Text { anchors.right: parent.right; y: 19.5; text: qsTr("Slow"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; font.variableAxes: ({ "opsz": 10 }); renderType: Text.NativeRendering }
            }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 2; y: 86; width: 76.5; horizontalAlignment: Text.AlignRight; text: qsTr("Direction:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }

        // U | D | L | R segmented control (102, 85.5, 85x20, r=5) — keep directional buttons physically LTR
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 102; y: 85.5; width: 85; height: 20; radius: 5
            color: root.btnBg
            readonly property var dirs: ["U", "D", "L", "R"]
            Item {
                anchors.fill: parent
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                Row {
                    anchors.fill: parent
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            width: 21.25; height: 20; radius: 5
                            color: index === root.directionIndex ? root.segSelBg : "transparent"
                            Text {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: 0.5
                                text: ["U", "D", "L", "R"][index]
                                color: index === root.directionIndex ? root.segSelInk : root.ink
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: (index === root.directionIndex && root.activeControls) ? Font.Medium : Font.Normal
                                font.variableAxes: ({ "opsz": 11 })
                                renderType: Text.NativeRendering
                            }
                            Rectangle {
                                visible: index > 0 && index !== root.directionIndex && (index - 1) !== root.directionIndex
                                anchors.left: parent.left; y: 4; width: 1; height: 12
                                color: root.segDiv
                            }
                            MouseArea {
                                objectName: "slideshowDir_" + index
                                anchors.fill: parent
                                enabled: root.transitionEnabled
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (!root.hosted)
                                        root.directionIndex = index;
                                    root.directionIndexRequested(index);
                                }
                            }
                        }
                    }
                }
            }
        }

        Text { anchors.left: parent.left; anchors.leftMargin: 2; y: 111; width: 76.5; horizontalAlignment: Text.AlignRight; text: qsTr("Preview:"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }

        // Dropdown menu for transitionChoices (above sliders)
        Rectangle {
            visible: root.menuOpen
            anchors.left: parent.left; anchors.leftMargin: 84; y: 40; width: 108
            height: transitionMenuCol.implicitHeight + 8
            radius: 7
            z: 20
            color: root.dark ? "#323030" : "#ffffff"
            border.width: 1
            border.color: root.dark ? "#545252" : "#d4d4d4"

            Column {
                id: transitionMenuCol
                anchors.left: parent.left; anchors.leftMargin: 4; y: 4; width: parent.width - 8
                Repeater {
                    model: root.transitionChoices
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        objectName: "slideshowTransitionOpt_" + index
                        width: parent.width; height: 22; radius: 5
                        color: trOptMa.containsMouse
                            ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg)
                            : "transparent"
                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 8; anchors.right: parent.right; anchors.rightMargin: 8; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter
                            text: root.transitionLabel(modelData)
                            textFormat: Text.PlainText
                            color: trOptMa.containsMouse ? "#ffffff" : root.ink
                            font.family: Theme.uiFont; font.pixelSize: 12
                            font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                        }
                        MouseArea {
                            id: trOptMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const key = root.transitionKey(modelData);
                                root.menuOpen = false;
                                if (!root.hosted)
                                    root.transitionName = key;
                                root.transitionNameRequested(key);
                            }
                        }
                    }
                }
            }
        }
    }
}

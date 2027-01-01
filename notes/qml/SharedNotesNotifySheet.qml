import QtQuick
import QtQuick.Effects
import Ambrosia

// Shared Notes Notifications onboarding sheet, pixel-matched to macOS 27.3 Notes'
// ICMAllowNotificationsWindowController.nib (480×600 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card
    property var onContinue: null

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color ctrlFill: (activeControls && !matchNib)
        ? "#017aff"
        : (dark ? "#3b3a3a" : "#efefef")
    readonly property color ctrlPressed: (activeControls && !matchNib) ? "#0066d6" : (dark ? "#4a4949" : "#dadada")
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: (activeControls && !matchNib) ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    function open(cb) {
        onContinue = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onContinue = null;
    }

    visible: false
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 480
        height: 600
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // Top hero notification-preview banner (x=0, y=0, w=480, h=265, live only)
        // Decorative desktop illustration stays physically LTR.
        Item {
            visible: !sheet.matchNib
            anchors.left: parent.left
            anchors.right: parent.right
            y: 0
            height: 265
            clip: true
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            // Desktop backdrop vertical gradient
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: sheet.dark ? "#030303" : "#fdfdfd" }
                    GradientStop { position: 1.0; color: sheet.dark ? "#161616" : "#ededed" }
                }
            }

            // Cropped desktop window mockup (top-right corner at x=414.5, y=45, radius=27)
            // Drawn via Canvas so the top-right rounded corner clips the titlebar cleanly.
            Canvas {
                anchors.left: parent.left
                y: 45
                width: 414.5
                height: 220
                property bool isDark: sheet.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    const w = width;
                    const h = height;
                    const r = 27;
                    ctx.save();
                    ctx.beginPath();
                    ctx.moveTo(0, 0);
                    ctx.lineTo(w - r, 0);
                    ctx.arcTo(w, 0, w, r, r);
                    ctx.lineTo(w, h);
                    ctx.lineTo(0, h);
                    ctx.closePath();
                    ctx.clip();

                    // Window titlebar strip (y=45..72.5)
                    ctx.fillStyle = isDark ? "#4b4c4e" : "#bcbdbe";
                    ctx.fillRect(0, 0, w, 27.5);

                    // Window body gradient (y=72.5..265)
                    const g = ctx.createLinearGradient(0, 27.5, 0, h);
                    g.addColorStop(0.0, isDark ? "#2d2d2d" : "#d7d7d7");
                    g.addColorStop(1.0, isDark ? "#383838" : "#cecece");
                    ctx.fillStyle = g;
                    ctx.fillRect(0, 27.5, w, h - 27.5);
                    ctx.restore();
                }
            }

            // Soft drop shadow beneath floating notification pill
            MultiEffect {
                source: notifPill
                anchors.fill: notifPill
                shadowEnabled: true
                shadowColor: sheet.dark ? "#55000000" : "#3a000000"
                shadowBlur: 0.65
                shadowVerticalOffset: 8
                shadowHorizontalOffset: 0
            }

            // Floating notification preview pill (x=105.5, y=106, w=276, h=64.5, radius=22)
            Rectangle {
                id: notifPill
                anchors.left: parent.left
                anchors.leftMargin: 105.5
                y: 106
                width: 276
                height: 64.5
                radius: 22
                color: sheet.dark ? "#4f4f50" : "#ffffff"

                // Original Ambrosia miniature Notes pad icon (x=12, y=11.5, w=40.5, h=41.5, r=10)
                Canvas {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    y: 11.5
                    width: 40.5
                    height: 41.5
                    property bool isDark: sheet.dark
                    onIsDarkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        const w = width, h = height, r = 10;
                        ctx.save();
                        ctx.beginPath();
                        ctx.moveTo(r, 0);
                        ctx.lineTo(w - r, 0);
                        ctx.arcTo(w, 0, w, r, r);
                        ctx.lineTo(w, h - r);
                        ctx.arcTo(w, h, w - r, h, r);
                        ctx.lineTo(r, h);
                        ctx.arcTo(0, h, 0, h - r, r);
                        ctx.lineTo(0, r);
                        ctx.arcTo(0, 0, r, 0, r);
                        ctx.closePath();
                        ctx.clip();

                        // Yellow notepad header
                        const yg = ctx.createLinearGradient(0, 0, 0, 10.5);
                        yg.addColorStop(0.0, isDark ? "#f8d32d" : "#ffe655");
                        yg.addColorStop(1.0, isDark ? "#deb30c" : "#ffd635");
                        ctx.fillStyle = yg;
                        ctx.fillRect(0, 0, w, 10.5);

                        // Body gradient
                        const bg = ctx.createLinearGradient(0, 10.5, 0, h);
                        bg.addColorStop(0.0, isDark ? "#292929" : "#f9f8f7");
                        bg.addColorStop(1.0, isDark ? "#151515" : "#eaeaea");
                        ctx.fillStyle = bg;
                        ctx.fillRect(0, 10.5, w, h - 10.5);

                        // Perforated tear-line dots
                        ctx.fillStyle = isDark ? "#5a5a5a" : "#d0cab8";
                        for (let i = 0; i < 13; i++) {
                            ctx.beginPath();
                            ctx.arc(2.25 + i * 3.0, 11.75, 0.75, 0, Math.PI * 2);
                            ctx.fill();
                        }

                        // Ruled note lines
                        ctx.fillStyle = isDark ? "#666666" : "#c8c8c8";
                        ctx.fillRect(0, 20.5, w, 1);
                        ctx.fillRect(0, 31.0, w, 1);
                        ctx.restore();

                        // Subtle rim stroke
                        ctx.strokeStyle = isDark ? "#353535" : "#e3e2e0";
                        ctx.lineWidth = 0.5;
                        ctx.beginPath();
                        ctx.moveTo(r, 0.25);
                        ctx.lineTo(w - r, 0.25);
                        ctx.arcTo(w - 0.25, 0.25, w - 0.25, r, r - 0.25);
                        ctx.lineTo(w - 0.25, h - r);
                        ctx.arcTo(w - 0.25, h - 0.25, w - r, h - 0.25, r - 0.25);
                        ctx.lineTo(r, h - 0.25);
                        ctx.arcTo(0.25, h - 0.25, 0.25, h - r, r - 0.25);
                        ctx.lineTo(0.25, r);
                        ctx.arcTo(0.25, 0.25, r, 0.25, r - 0.25);
                        ctx.closePath();
                        ctx.stroke();
                    }
                }

                // Title placeholder bar (x=64.5, y=11.5, w=77.5, h=13, r=4)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 64.5
                    y: 11.5
                    width: 77.5
                    height: 13
                    radius: 4
                    color: sheet.dark ? "#7d7d81" : "#dcdcdc"
                }

                // Body placeholder line 1 (x=64.5, y=32.5, w=189.5, h=6.5, r=3.25)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 64.5
                    y: 32.5
                    width: 189.5
                    height: 6.5
                    radius: 3.25
                    color: sheet.dark ? "#7e7e82" : "#dcdcdc"
                }

                // Body placeholder line 2 (x=64.5, y=47, w=189.5, h=6.5, r=3.25)
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 64.5
                    y: 47
                    width: 189.5
                    height: 6.5
                    radius: 3.25
                    color: sheet.dark ? "#7f7f83" : "#dcdcdc"
                }
            }
        }

        // 26pt centered headline (x=20, y=301, w=440, h=31)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 301
            width: 440
            height: 31
            text: qsTr("Keep Up with Your Shared Notes")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 26
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 26 })
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        // 13pt centered subtitle (x=20, y=354.5, w=440, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 354.5
            width: 440
            height: 16
            text: qsTr("Get notified when others make changes in your shared notes.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        // 1pt horizontal separator (y=530.5)
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: 530.5
            height: 1
            color: sheet.sepColor
        }

        // Tahoe pill "Continue" button (x=377.5, y=552, w=82.5, h=28, radius=14)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 377.5
            y: 552
            width: 82.5
            height: 28
            radius: 14
            color: contArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Continue")
                color: sheet.btnInk
                renderType: Text.NativeRendering
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.weight: (sheet.activeControls && !sheet.matchNib) ? Font.Medium : Font.Normal
                font.variableAxes: ({ "opsz": 13 })
            }

            MouseArea {
                id: contArea
                anchors.fill: parent
                onClicked: {
                    const cb = sheet.onContinue;
                    sheet.dismiss();
                    if (cb) cb();
                }
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }


    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
}

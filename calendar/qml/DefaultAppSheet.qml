import QtQuick
import QtQuick.Effects
import Ambrosia

// Default Calendar App confirmation sheet, pixel-matched to macOS 27.3 Calendar's
// DefaultApp.nib (476×171 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property bool dontShowAgain: false
    property var onConfirm: null

    readonly property color ground: Theme.dark ? "#242222" : "#ffffff"
    readonly property color ctrlFill: activeControls
        ? (Theme.dark ? "#3b3a3a" : "#efefef")
        : (Theme.dark ? "#2f2f2f" : "#f7f7f7")
    readonly property color ctrlPressed: Theme.dark ? "#4a4949" : "#dfdfdf"
    readonly property color accentBlue: "#017aff"
    readonly property color accentPressed: "#0066d6"
    readonly property color checkOnFill: activeControls
        ? (Theme.dark ? "#0d7eff" : "#0078fb")
        : (Theme.dark ? "#3e3e3e" : "#cbcbcb")
    readonly property color checkOffFill: Theme.dark ? "#403f3f" : "#ebebeb"
    readonly property color checkGlyph: activeControls
        ? "#ffffff"
        : (Theme.dark ? "#e5e5e5" : "#303030")
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    function open(cb) {
        dontShowAgain = false;
        onConfirm = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onConfirm = null;
    }

    function submit() {
        const cb = onConfirm;
        const suppress = dontShowAgain;
        dismiss();
        if (cb)
            cb(suppress);
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 476
        height: 171
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 64×64 icon slot (20, 17)
        Canvas {
            x: 20
            y: 17
            width: 64
            height: 64
            onPaint: {
                const c = getContext("2d");
                c.clearRect(0, 0, width, height);
                c.fillStyle = "#48b6ee";
                c.beginPath();
                c.roundedRect(3, 8, 22, 11, 3, 3);
                c.fill();
                c.beginPath();
                c.roundedRect(3, 12, 58, 42, 4, 4);
                c.fill();
                const g = c.createLinearGradient(0, 16, 0, 56);
                g.addColorStop(0, "#68caf8");
                g.addColorStop(1, "#3baae6");
                c.fillStyle = g;
                c.beginPath();
                c.roundedRect(3, 17, 58, 39, 4, 4);
                c.fill();
            }
        }

        // Bold 13pt heading (100, 17, 356×32)
        Text {
            x: 100
            y: 17
            width: 356
            text: "Would you like to make Calendar your default calendar application?"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Bold
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // 11pt body (100, 57, 356×28)
        Text {
            x: 100
            y: 57
            width: 356
            text: "Calendar will be used to open calendars, event invitations, and calendar subscriptions."
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // Small checkbox (100, 93, 14×14, r=4) + 11pt label
        Item {
            x: 100
            y: 93
            width: 190
            height: 14

            Rectangle {
                width: 14
                height: 14
                radius: 4
                color: sheet.dontShowAgain ? sheet.checkOnFill : sheet.checkOffFill

                Canvas {
                    anchors.fill: parent
                    visible: sheet.dontShowAgain
                    property bool dark: Theme.dark
                    property bool act: sheet.activeControls
                    onDarkChanged: requestPaint()
                    onActChanged: requestPaint()
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d");
                        c.clearRect(0, 0, width, height);
                        c.strokeStyle = sheet.checkGlyph;
                        c.lineWidth = 1.5;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(3.3, 7.2);
                        c.lineTo(5.8, 9.7);
                        c.lineTo(10.5, 4.2);
                        c.stroke();
                    }
                }
            }

            Text {
                x: 19
                y: 0
                height: 14
                text: "Don’t show this dialog again"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.dontShowAgain = !sheet.dontShowAgain
            }
        }

        // Cancel button (268, 127, 72×24, r=6)
        Rectangle {
            x: 268
            y: 127
            width: 72
            height: 24
            radius: 6
            color: cancelArea.pressed ? sheet.ctrlPressed : sheet.ctrlFill

            Text {
                anchors.centerIn: parent
                text: "Cancel"
                color: sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: cancelArea
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }

        // Make Default button (352, 127, 104×24, r=6)
        Rectangle {
            x: 352
            y: 127
            width: 104
            height: 24
            radius: 6
            color: okArea.pressed ? sheet.accentPressed : (sheet.activeControls ? sheet.accentBlue : sheet.ctrlFill)

            Text {
                anchors.centerIn: parent
                text: "Make Default"
                color: sheet.activeControls ? "#ffffff" : sheet.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                id: okArea
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Keys.onReturnPressed: submit()
}

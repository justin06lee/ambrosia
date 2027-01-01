import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Smart Folders sheet, pixel-matched to macOS 27.3 Notes'
// LearnMoreSmartFoldersWindow.nib (580×704 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card
    signal openLearnMoreTags()

    readonly property color ground: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#d9d9d9" : "#515151"
    readonly property color linkBlue: "#017aff"

    function open() { visible = true; }
    function dismiss() { visible = false; }

    visible: false
    z: 96

    Rectangle {
        visible: !sheet.matchNib
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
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
        width: 580
        height: 704
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // Original Ambrosia golden-amber 8-tooth gear hero emblem (centered y=24..108, live only)
        Canvas {
            visible: !sheet.matchNib
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            width: 84
            height: 84
            property bool isDark: sheet.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.translate(width / 2, height / 2);
                const gold = isDark ? "#f9b800" : "#e5a300";
                ctx.strokeStyle = gold;
                ctx.fillStyle = gold;
                // 8 gear teeth around outer ring
                for (let i = 0; i < 8; i++) {
                    ctx.save();
                    ctx.rotate(i * Math.PI / 4);
                    ctx.beginPath();
                    ctx.roundedRect(-6.5, -39, 13, 14, 4, 4);
                    ctx.fill();
                    ctx.restore();
                }
                // Outer gear body ring
                ctx.lineWidth = 10;
                ctx.beginPath();
                ctx.arc(0, 0, 26, 0, Math.PI * 2);
                ctx.stroke();
                // Inner hub ring
                ctx.lineWidth = 6.5;
                ctx.beginPath();
                ctx.arc(0, 0, 11.5, 0, Math.PI * 2);
                ctx.stroke();
            }
        }

        // "Why Smart Folders?" (x=32, y=129, w=516, h=19)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 129
            width: 516
            height: 19
            text: qsTr("Why Smart Folders?")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        // Intro (x=32, y=150.5, w=516)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 150.5
            width: 516
            text: qsTr("Smart Folders let you automatically collect notes based on filters. You can choose to include notes based on:")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // Filter summary grid (shown in live mode inside the 516×230 slot at y=198)
        Grid {
            visible: !sheet.matchNib
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 204
            width: 516
            columns: 2
            rowSpacing: 14
            columnSpacing: 24
            Repeater {
                model: [
                    qsTr("Tags (#Recipes, #Work)"),
                    qsTr("Date Created"),
                    qsTr("Date Modified"),
                    qsTr("Shared Notes"),
                    qsTr("Mentions"),
                    qsTr("Checklists"),
                    qsTr("Attachments"),
                    qsTr("Folders"),
                    qsTr("Quick Notes"),
                    qsTr("Pinned Notes"),
                ]
                Text {
                    required property string modelData
                    width: 240
                    text: "•  " + modelData
                    color: sheet.bodyInk
                    renderType: Text.NativeRendering
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ "opsz": 13 })
                }
            }
        }

        // "Example:" (x=32, y=444, w=516, h=19)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 444
            width: 516
            height: 19
            text: qsTr("Example:")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        // Example body (x=32, y=465.5, w=516)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 465.5
            width: 516
            text: qsTr("Combine a #Recipes tag filter with a creation date filter for a Smart Folder with recipes gathered in the past month.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Creating Smart Folders" (x=32, y=521, w=516, h=19)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 521
            width: 516
            height: 19
            text: qsTr("Creating Smart Folders")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        // Bullets (x=32, y=542.5, w=508)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 542.5
            width: 508
            text: sheet.matchNib ? "• To make a Smart Folder, click _SYMBOL_PLUS_CIRCLE_DO_NOT_LOCALIZE, then select the Make into Smart Folder checkbox.\n• You can also make regular folders into Smart Folders. Select the folder, then choose File > Convert to Smart Folder." : qsTr("• To make a Smart Folder, click New Folder (+), then select the Make into Smart Folder checkbox.\n• You can also make regular folders into Smart Folders. Select the folder, then choose File > Convert to Smart Folder.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Learn more about tags…" link (x=32, y=608.5, h=16)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 608.5
            height: 16
            text: sheet.matchNib ? "Learn more about tags..." : "Learn more about tags…"
            color: sheet.linkBlue
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    sheet.dismiss();
                    sheet.openLearnMoreTags();
                }
            }
        }

        // Footer guide line (x=32, y=640.5, w=516)
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            y: 640.5
            width: 516
            text: sheet.matchNib ? "Check out our _HOW_TO_DO_NOT_LOCALIZE for even more ideas on how to use Smart Folders." : "Check out the Notes User Guide for even more ideas on how to use Smart Folders."
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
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

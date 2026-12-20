import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Smart Folders sheet, pixel-matched to macOS 27.3 Notes'
// LearnMoreSmartFoldersWindow.nib (580×704 pt).
Item {
    id: sheet

    property var window: null
    property bool matchNib: false
    property alias cardItem: card
    signal openLearnMoreTags()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headingInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color linkBlue: Theme.dark ? "#0a84ff" : "#007aff"

    function open() { visible = true; }
    function dismiss() { visible = false; }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: sheet.dismiss() }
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
        width: 580
        height: 704
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // "Why Smart Folders?" (x=32, y=129, w=516, h=19)
        Text {
            x: 32
            y: 129
            width: 516
            height: 19
            text: "Why Smart Folders?"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        // Intro (x=32, y=150, w=516)
        Text {
            x: 32
            y: 150
            width: 516
            text: "Smart Folders let you automatically collect notes based on filters. You can choose to include notes based on:"
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // Filter summary grid (shown in live mode inside the 516×230 slot at y=198)
        Grid {
            visible: !sheet.matchNib
            x: 32
            y: 204
            width: 516
            columns: 2
            rowSpacing: 14
            columnSpacing: 24
            Repeater {
                model: [
                    "Tags (#Recipes, #Work)",
                    "Date Created",
                    "Date Modified",
                    "Shared Notes",
                    "Mentions",
                    "Checklists",
                    "Attachments",
                    "Folders",
                    "Quick Notes",
                    "Pinned Notes",
                ]
                Text {
                    required property string modelData
                    width: 240
                    text: "•  " + modelData
                    color: sheet.bodyInk
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }
            }
        }

        // "Example:" (x=32, y=444, w=516, h=19)
        Text {
            x: 32
            y: 444
            width: 516
            height: 19
            text: "Example:"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        // Example body (x=32, y=465, w=516)
        Text {
            x: 32
            y: 465
            width: 516
            text: "Combine a #Recipes tag filter with a creation date filter for a Smart Folder with recipes gathered in the past month."
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Creating Smart Folders" (x=32, y=521, w=516, h=19)
        Text {
            x: 32
            y: 521
            width: 516
            height: 19
            text: "Creating Smart Folders"
            color: sheet.headingInk
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        // Bullets (x=32, y=542, w=516)
        Text {
            x: 32
            y: 542
            width: 516
            text: sheet.matchNib
                ? "• To make a Smart Folder, click _SYMBOL_PLUS_CIRCLE_DO_NOT_LOCALIZE, then select the Make into Smart Folder checkbox.\n• You can also make regular folders into Smart Folders. Select the folder, then choose File > Convert to Smart Folder."
                : "• To make a Smart Folder, click New Folder (+), then select the Make into Smart Folder checkbox.\n• You can also make regular folders into Smart Folders. Select the folder, then choose File > Convert to Smart Folder."
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }

        // "Learn more about tags…" link (x=32, y=608, h=16)
        Text {
            x: 32
            y: 608
            height: 16
            text: "Learn more about tags…"
            color: sheet.linkBlue
            font.family: Theme.uiFont
            font.pixelSize: 13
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

        // Footer guide line (x=32, y=640, w=516)
        Text {
            x: 32
            y: 640
            width: 516
            text: sheet.matchNib
                ? "Check out our _HOW_TO_DO_NOT_LOCALIZE for even more ideas on how to use Smart Folders."
                : "Check out the Notes User Guide for even more ideas on how to use Smart Folders."
            color: sheet.bodyInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            lineHeight: 16
            lineHeightMode: Text.FixedHeight
            wrapMode: Text.WordWrap
        }
    }

    Keys.onEscapePressed: dismiss()
}

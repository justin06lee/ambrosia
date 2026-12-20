import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Tags sheet, pixel-matched to macOS 27.3 Notes'
// LearnMoreTagsWindow.nib (652×750 pt).
Item {
    id: sheet

    property var window: null
    property bool matchNib: false
    property alias cardItem: card
    signal openLearnMoreSmartFolders()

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
        width: 652
        height: 750
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(12, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // "Why Tags?" (x=32, y=129, w=588, h=19)
        Text {
            x: 32; y: 129; width: 588; height: 19
            text: "Why Tags?"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 32; y: 150; width: 588
            text: "Tags let you quickly and automatically organize notes.\n\nJust type your tag anywhere in the body of a note. You can add multiple tags to a note to categorize it with multiple topics - for example #Activities, #Cooking, and #Kids.\n\nYou can use the tag browser or search bar to filter or find notes based on tags. "
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Using Tags and Folders Together" (x=32, y=270)
        Text {
            x: 32; y: 270; width: 588; height: 19
            text: "Using Tags and Folders Together"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 32; y: 291; width: 588
            text: "Folders are a great way to organize your notes into broad areas like work or personal projects. Tags work well for more specific categories like #Hiring or #Taxes."
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Adding Tags" (x=32, y=347)
        Text {
            x: 32; y: 347; width: 588; height: 19
            text: "Adding Tags"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 32; y: 368; width: 588
            text: "• Type #, then a keyword to create or use a tag in your note. \n• Look out for tag suggestions as you type."
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "The Tag Browser" (x=32, y=424)
        Text {
            x: 32; y: 424; width: 588; height: 19
            text: "The Tag Browser"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 32; y: 445; width: 588; height: 16
            text: "Any tag you create is automatically added as a button in the tag browser."
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        // Sample tag pill cloud in live mode (y=486..556)
        Flow {
            visible: !sheet.matchNib
            x: 32; y: 486; width: 588; spacing: 8
            Repeater {
                model: ["#Activities", "#Cooking", "#Hiring", "#Kids", "#Recipes", "#Taxes", "#Travel", "#Work"]
                Rectangle {
                    required property string modelData
                    width: tagLbl.implicitWidth + 18
                    height: 24
                    radius: 12
                    color: Theme.dark ? "#2c2c2e" : "#f0f0f2"
                    border.width: 1
                    border.color: Theme.dark ? "#3a3a3c" : "#d8d8dc"
                    Text {
                        id: tagLbl
                        anchors.centerIn: parent
                        text: modelData
                        color: sheet.bodyInk
                        font.family: Theme.uiFont; font.pixelSize: 12
                    }
                }
            }
        }

        // Drag/drop instructions (x=32, y=577)
        Text {
            x: 32; y: 577; width: 588
            text: "Just click one or more tag buttons to view tagged notes across all of your folders.\n\nYou can also use the browser to add tags to a note. Just drag and drop a note onto a tag button."
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Smart Folders" (x=32, y=649)
        Text {
            x: 32; y: 649; width: 588; height: 19
            text: "Smart Folders"
            color: sheet.headingInk
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: 32; y: 670; width: 588; height: 16
            text: "Create custom Smart Folders to gather and view notes you have tagged."
            color: sheet.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        // "Learn More…" link (x=32, y=702, h=16)
        Text {
            x: 32; y: 702; height: 16
            text: "Learn More…"
            color: sheet.linkBlue
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    sheet.dismiss();
                    sheet.openLearnMoreSmartFolders();
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}

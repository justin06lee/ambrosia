import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Tags sheet, pixel-matched to macOS 26 Reminders'
// TTRMLearnMoreTagsWindow.nib (530×800 pt scrollable guide).
Item {
    id: sheet

    property var window: null
    property bool matchNib: false
    property alias cardItem: card
    signal openSmartListsGuide()

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e0e0e0" : "#3a3a3a"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"

    function open() {
        scroll.contentY = 0;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea {
            anchors.fill: parent
            onClicked: sheet.dismiss()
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
        width: 530
        height: 800
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Flickable {
            id: scroll
            anchors.fill: parent
            contentWidth: 530
            contentHeight: 933
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Text { x: 20; y: 123; width: 490; height: 19; text: "Why Tags?"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 158; width: 490; text: "Tags let you quickly and automatically organize reminders. Tap # and type one or more keywords."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 206; width: 490; height: 16; text: "Example"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 238; width: 490; text: "Create a reminder to get birthday cake ingredients with tags like #Kids, #Errands, #Groceries."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 349; width: 490; text: "You can use the tag browser or search bar to filter or find reminders based on tags."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 397; width: 490; height: 19; text: "Using Tags and Lists Together"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 432; width: 490; text: "Lists are a great way to organize your reminders into broad areas like work or home. Tags work well for more specific categories like #NewProject or #Renovation — or activities like #Calls or #Emails."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 496; width: 490; height: 19; text: "Adding Tags"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 531; width: 490; text: " • Click # from the quick toolbar, then type a keyword. You can also add a tag directly in the reminder title by typing the # sign.\n • Look out for tag suggestions in the Quick Toolbar as you type."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 595; width: 490; height: 19; text: "The Tag Browser"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 630; width: 490; text: "Any tag you create is automatically added as a button in the tag browser."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 762; width: 490; text: "Just click one or more tag buttons to view tagged reminders across all of your lists.\nYou can also use the browser to add tags to a reminder. Just drag and drop a reminder onto a tag button."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { x: 20; y: 842; width: 490; height: 19; text: "Smart Lists"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Text { x: 20; y: 877; width: 475; text: "Combine tags with Smart Lists to create custom lists tailored to your workflow."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text {
                x: 20
                y: 897
                height: 16
                text: "Learn More…"
                color: sheet.accentBlue
                font.family: Theme.uiFont
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        sheet.dismiss();
                        sheet.openSmartListsGuide();
                    }
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}

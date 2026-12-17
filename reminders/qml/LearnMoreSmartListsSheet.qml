import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Smart Lists sheet, pixel-matched to macOS 26 Reminders'
// TTRMLearnMoreCSLWindow.nib (530×626 pt).
Item {
    id: sheet

    property var window: null
    property bool matchNib: false
    property alias cardItem: card

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color headingInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color bodyInk: Theme.dark ? "#e0e0e0" : "#3a3a3a"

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
        width: 530
        height: 626
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        Text { x: 20; y: 123; width: 490; height: 19; text: "Why Smart Lists?"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 158; width: 490; text: "Smart Lists let you automatically collect reminders based on filters. You can choose to include reminders based on:"; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        Text { x: 20; y: 248; width: 490; height: 16; text: "Example"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 280; width: 490; text: "Combine #Errands + Afternoon + In the Next 1 Day for a personal task list to complete later today."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        Text { x: 20; y: 328; width: 490; height: 19; text: "Creating Smart Lists"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Text {
            x: 20; y: 363; width: 490
            text: sheet.matchNib
                ? "To make a Smart List, click _SYMBOL_PLUS_CIRCLE_DO_NOT_LOCALIZE Add List then choose Smart List as the List Type.\nSmart Lists can also be created directly from the tag browser. Select one or more tags and choose File > Create Smart List.\nYou can make regular lists into Smart Lists. Select the list, then choose File > Convert to Smart List."
                : "To make a Smart List, click Add List (+) then choose Smart List as the List Type.\nSmart Lists can also be created directly from the tag browser. Select one or more tags and choose File > Create Smart List.\nYou can make regular lists into Smart Lists. Select the list, then choose File > Convert to Smart List."
            color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        Text { x: 20; y: 475; width: 490; height: 19; text: "Add Reminders to Smart Lists"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 510; width: 490; text: "When you add a reminder to a Smart List, tags and other properties of the list are automatically applied to the reminder. For example, adding a reminder to a flag-based Smart List will add a flag to the reminder."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        Text {
            x: 20; y: 574; width: 490
            text: sheet.matchNib
                ? "Check out our _HOW_TO_DO_NOT_LOCALIZE for even more ideas on how to use Smart Lists."
                : "Check out the Reminders User Guide for even more ideas on how to use Smart Lists."
            color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }
    }

    Keys.onEscapePressed: dismiss()
}

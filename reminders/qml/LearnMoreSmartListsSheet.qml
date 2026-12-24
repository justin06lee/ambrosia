import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Smart Lists sheet, pixel-matched to macOS 27.3 Reminders'
// TTRMLearnMoreCSLWindow.nib (530×626 pt).
Item {
    id: sheet

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#dadada" : "#515151"

    function open() { visible = true; }
    function dismiss() { visible = false; }

    implicitWidth: 530
    implicitHeight: 626
    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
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
        y: sheet.matchNib ? 0 : Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // Hand-drawn Smart Lists hero emblem (5 stacked rounded icon badges, centered y=14..102)
        Item {
            x: 140; y: 14; width: 250; height: 88
            Repeater {
                model: [
                    { x: 16, y: 24, w: 34, h: 34, r: 9, bg: "#fff5d6", glyph: "•••", ink: "#c89618", rot: -12 },
                    { x: 46, y: 16, w: 48, h: 48, r: 12, bg: "#b5e6b5", glyph: "$", ink: "#2d7a36", rot: -7 },
                    { x: 158, y: 16, w: 48, h: 48, r: 12, bg: "#e0b8e8", glyph: "▤", ink: "#7c3b8a", rot: 7 },
                    { x: 198, y: 26, w: 32, h: 32, r: 9, bg: "#ffe4c4", glyph: "★", ink: "#c97a2b", rot: 12 },
                    { x: 93, y: 8, w: 66, h: 66, r: 16, bg: "#a8d8f8", glyph: "⌂", ink: "#1b5f9e", rot: 0 }
                ]
                Rectangle {
                    required property var modelData
                    x: modelData.x; y: modelData.y; width: modelData.w; height: modelData.h; radius: modelData.r
                    color: modelData.bg; rotation: modelData.rot
                    Text { anchors.centerIn: parent; text: modelData.glyph; color: modelData.ink; font.family: Theme.uiFont; font.pixelSize: Math.round(parent.width * 0.44); font.weight: Font.Bold }
                }
            }
            Rectangle {
                x: 138; y: 48; width: 32; height: 32; radius: 16; color: "#0a84ff"
                Text { anchors.centerIn: parent; text: "⚙"; color: "#ffffff"; font.pixelSize: 18 }
            }
            Rectangle {
                x: 174; y: 55; width: 24; height: 24; radius: 12; color: "#bf5af2"
                Text { anchors.centerIn: parent; text: "⚙"; color: "#ffffff"; font.pixelSize: 13 }
            }
        }

        Text { x: 20; y: 123; width: 490; height: 19; text: "Why Smart Lists?"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 158; width: 490; text: "Smart Lists let you automatically collect reminders based on filters. You can choose to include reminders based on:"; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        // Filter category badges (y=206, 6 pills 36×26 r=6, 6pt gap)
        Row {
            x: 20; y: 206; spacing: 6
            Repeater {
                model: [
                    { bg: sheet.dark ? "#313541" : "#dce5ef", fg: sheet.dark ? "#8e9bb0" : "#5e6a78", glyph: "#" },
                    { bg: sheet.dark ? "#502324" : "#ffcfd2", fg: "#ff453a", glyph: "⊞" },
                    { bg: sheet.dark ? "#202c39" : "#e5f1ff", fg: "#0a84ff", glyph: "➤" },
                    { bg: sheet.dark ? "#202c39" : "#e5f1ff", fg: "#0a84ff", glyph: "◷" },
                    { bg: sheet.dark ? "#3a2e1f" : "#fff3e5", fg: "#ff9f0a", glyph: "⚑" },
                    { bg: sheet.dark ? "#292837" : "#eeeefb", fg: "#5e5ce6", glyph: "!" }
                ]
                Rectangle {
                    required property var modelData
                    width: 36; height: 26; radius: 6; color: modelData.bg
                    Text { anchors.centerIn: parent; text: modelData.glyph; color: modelData.fg; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
                }
            }
        }

        Text { x: 20; y: 248; width: 490; height: 16; text: "Example"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 280; width: 490; text: "Combine #Errands + Afternoon + In the Next 1 Day for a personal task list to complete later today."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        Text { x: 20; y: 328; width: 490; height: 19; text: "Creating Smart Lists"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        Text {
            x: 20; y: 363; width: 468
            text: sheet.matchNib
                ? "To make a Smart List, click _SYMBOL_PLUS_CIRCLE_DO_NOT_LOCALIZE Add List then choose Smart List as the List Type.\nSmart Lists can also be created directly from the tag browser. Select one or more tags and choose File > Create Smart List.\nYou can make regular lists into Smart Lists. Select the list, then choose File > Convert to Smart List."
                : "To make a Smart List, click Add List (+) then choose Smart List as the List Type.\nSmart Lists can also be created directly from the tag browser. Select one or more tags and choose File > Create Smart List.\nYou can make regular lists into Smart Lists. Select the list, then choose File > Convert to Smart List."
            color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        Text { x: 20; y: 475; width: 490; height: 19; text: "Add Reminders to Smart Lists"; color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Medium; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
        Text { x: 20; y: 510; width: 490; text: "When you add a reminder to a Smart List, tags and other properties of the list are automatically applied to the reminder. For example, adding a reminder to a flag-based Smart List will add a flag to the reminder."; color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

        Text {
            x: 20; y: 574; width: 490
            text: sheet.matchNib
                ? "Check out our _HOW_TO_DO_NOT_LOCALIZE for even more ideas on how to use Smart Lists."
                : "Check out the Reminders User Guide for even more ideas on how to use Smart Lists."
            color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}

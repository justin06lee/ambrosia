import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Tags sheet, pixel-matched to macOS 27.3 Reminders'
// TTRMLearnMoreTagsWindow.nib (530×800 pt scrollable guide).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card
    signal openSmartListsGuide()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#dadada" : "#515151"
    readonly property color accentBlue: dark ? "#067eff" : "#0078f9"

    function open() {
        scroll.contentY = 0;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    implicitWidth: 530
    implicitHeight: 800
    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#66000000" : "#33000000"
        visible: !sheet.matchNib
        MouseArea {
            anchors.fill: parent
            onClicked: sheet.dismiss()
        }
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
        width: 530
        height: 800
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(16, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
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

            // Hand-drawn '#' hero emblem (x=188..327, y=12..95)
            Item {
                anchors.left: parent.left; anchors.leftMargin: 185; y: 10; width: 150; height: 90
                Text { anchors.left: parent.left; anchors.leftMargin: 40; y: 4; text: "#"; color: "#7aa7e8"; font.family: Theme.uiFont; font.pixelSize: 74; font.weight: Font.Bold }
                Text { anchors.left: parent.left; anchors.leftMargin: 6; y: 8; text: "#"; color: "#6889b8"; font.family: Theme.uiFont; font.pixelSize: 28; font.weight: Font.Bold }
                Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 50; text: "#"; color: "#6889b8"; font.family: Theme.uiFont; font.pixelSize: 18; font.weight: Font.Bold }
                Text { anchors.left: parent.left; anchors.leftMargin: 106; y: 6; text: "#"; color: "#7aa7e8"; font.family: Theme.uiFont; font.pixelSize: 16; font.weight: Font.Bold }
                Text { anchors.left: parent.left; anchors.leftMargin: 96; y: 42; text: "#"; color: "#7aa7e8"; font.family: Theme.uiFont; font.pixelSize: 32; font.weight: Font.Bold }
            }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 123; width: 474; height: 19; horizontalAlignment: Text.AlignLeft; text: qsTr("Why Tags?"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 158.5; width: 474; horizontalAlignment: Text.AlignLeft; text: qsTr("Tags let you quickly and automatically organize reminders. Tap # and type one or more keywords."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 206.5; width: 474; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Example"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 238.5; width: 474; horizontalAlignment: Text.AlignLeft; text: qsTr("Create a reminder to get birthday cake ingredients with tags like #Kids, #Errands, #Groceries."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            // Example reminder card illustration (20, 286, 246×47, r=8)
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 286; width: 246; height: 47; radius: 8
                color: sheet.dark ? "#1c1c1e" : "#ffffff"; border.width: 1; border.color: sheet.dark ? "#404044" : "#dcdcdd"
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; y: 10; width: 14; height: 14; radius: 7; color: "transparent"; border.width: 1.5; border.color: sheet.dark ? "#5e5e5e" : "#c0c0c0" }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 34; y: 13; width: 170; height: 8; radius: 4; color: sheet.dark ? "#4c4c4c" : "#d0d0d0" }
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 34; y: 28; spacing: 8
                    Repeater {
                        model: [40, 48, 52]
                        Row {
                            required property int modelData
                            spacing: 4
                            Text { text: "#"; color: "#5e97e8"; font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Bold; font.variableAxes: ({ opsz: 10 }); renderType: Text.NativeRendering }
                            Rectangle { y: 4; width: modelData - 10; height: 5; radius: 2.5; color: sheet.dark ? "#3a4a60" : "#c8dcf5" }
                        }
                    }
                }
            }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 349; width: 455; horizontalAlignment: Text.AlignLeft; text: qsTr("You can use the tag browser or search bar to filter or find reminders based on tags."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 397; width: 474; height: 19; horizontalAlignment: Text.AlignLeft; text: qsTr("Using Tags and Lists Together"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 432; width: 474; horizontalAlignment: Text.AlignLeft; text: qsTr("Lists are a great way to organize your reminders into broad areas like work or home. Tags work well for more specific categories like #NewProject or #Renovation — or activities like #Calls or #Emails."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 496; width: 474; height: 19; horizontalAlignment: Text.AlignLeft; text: qsTr("Adding Tags"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 23.5; y: 531.5; width: 470.5; horizontalAlignment: Text.AlignLeft; text: qsTr("• Click # from the quick toolbar, then type a keyword. You can also add a tag directly in the reminder title by typing the # sign.") + "\n" + qsTr("• Look out for tag suggestions in the Quick Toolbar as you type."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 595; width: 474; height: 19; horizontalAlignment: Text.AlignLeft; text: qsTr("The Tag Browser"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 630; width: 474; horizontalAlignment: Text.AlignLeft; text: qsTr("Any tag you create is automatically added as a button in the tag browser."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            // Tag browser card illustration (20, 662, 246×84, r=8)
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 20; y: 662; width: 246; height: 84; radius: 8
                color: sheet.dark ? "#1c1c1e" : "#ffffff"; border.width: 1; border.color: sheet.dark ? "#404044" : "#dcdcdd"
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 12; y: 12; spacing: 8
                    Rectangle { width: 68; height: 26; radius: 6; color: sheet.dark ? "#353333" : "#ebebeb"; Rectangle { anchors.left: parent.left; anchors.leftMargin: 10; y: 10; width: 48; height: 6; radius: 3; color: sheet.dark ? "#555555" : "#c8c8c8" } }
                    Rectangle { width: 88; height: 26; radius: 6; color: "#0a84ff"; Text { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: "#"; color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering } Rectangle { anchors.left: parent.left; anchors.leftMargin: 22; y: 10; width: 54; height: 6; radius: 3; color: "#66b2ff" } }
                    Rectangle { width: 50; height: 26; radius: 6; color: sheet.dark ? "#353333" : "#ebebeb"; Text { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: "#"; color: sheet.dark ? "#9a9a9a" : "#707070"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering } Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 10; width: 20; height: 6; radius: 3; color: sheet.dark ? "#555555" : "#c8c8c8" } }
                }
                Row {
                    anchors.left: parent.left; anchors.leftMargin: 12; y: 46; spacing: 8
                    Repeater {
                        model: [62, 68, 72]
                        Rectangle {
                            required property int modelData
                            width: modelData; height: 26; radius: 6; color: sheet.dark ? "#353333" : "#ebebeb"
                            Text { anchors.left: parent.left; anchors.leftMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: "#"; color: sheet.dark ? "#9a9a9a" : "#707070"; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering }
                            Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 10; width: parent.width - 28; height: 6; radius: 3; color: sheet.dark ? "#555555" : "#c8c8c8" }
                        }
                    }
                }
            }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 762; width: 468; horizontalAlignment: Text.AlignLeft; text: qsTr("Just click one or more tag buttons to view tagged reminders across all of your lists.") + "\n" + qsTr("You can also use the browser to add tags to a reminder. Just drag and drop a reminder onto a tag button."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 842; width: 474; height: 19; horizontalAlignment: Text.AlignLeft; text: qsTr("Smart Lists"); color: sheet.headingInk; font.family: Theme.uiFont; font.pixelSize: 15; font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 877; width: 475; horizontalAlignment: Text.AlignLeft; text: qsTr("Combine tags with Smart Lists to create custom lists tailored to your workflow."); color: sheet.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap }

            Text {
                anchors.left: parent.left; anchors.leftMargin: 20
                y: 897
                height: 16
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Learn More…")
                color: sheet.accentBlue
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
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

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}

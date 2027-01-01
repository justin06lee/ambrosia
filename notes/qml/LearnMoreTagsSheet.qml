import QtQuick
import QtQuick.Effects
import Ambrosia

// Learn More About Tags sheet, pixel-matched to macOS 27.3 Notes'
// LearnMoreTagsWindow.nib (652×750 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool matchNib: false
    property alias cardItem: card
    signal openLearnMoreSmartFolders()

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
        width: 652
        height: 750
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(12, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        MouseArea { anchors.fill: parent; onClicked: {} }

        // Original Ambrosia golden-amber 5-hash cluster hero emblem (centered y=22..112, live only)
        Item {
            visible: !sheet.matchNib
            anchors.horizontalCenter: parent.horizontalCenter
            y: 22
            width: 150
            height: 90
            readonly property color gold: sheet.dark ? "#f9b800" : "#e5a300"
            Text { anchors.centerIn: parent; text: "#"; color: parent.gold; font.family: Theme.uiFont; font.pixelSize: 82; font.weight: Font.Black }
            Text { anchors.left: parent.left; anchors.leftMargin: 8; y: 4; text: "#"; color: parent.gold; font.family: Theme.uiFont; font.pixelSize: 38; font.weight: Font.Bold }
            Text { anchors.left: parent.left; anchors.leftMargin: 106; y: 2; text: "#"; color: parent.gold; font.family: Theme.uiFont; font.pixelSize: 22; font.weight: Font.Bold }
            Text { anchors.left: parent.left; anchors.leftMargin: 14; y: 54; text: "#"; color: parent.gold; font.family: Theme.uiFont; font.pixelSize: 22; font.weight: Font.Bold }
            Text { anchors.left: parent.left; anchors.leftMargin: 96; y: 42; text: "#"; color: parent.gold; font.family: Theme.uiFont; font.pixelSize: 38; font.weight: Font.Bold }
        }

        // "Why Tags?" (x=32, y=129, w=588, h=19)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 129; width: 588; height: 19
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Why Tags?")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 150.5; width: 588
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Tags let you quickly and automatically organize notes.") + "\n\n" + qsTr("Just type your tag anywhere in the body of a note. You can add multiple tags to a note to categorize it with multiple topics - for example #Activities, #Cooking, and #Kids.") + "\n\n" + qsTr("You can use the tag browser or search bar to filter or find notes based on tags.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Using Tags and Folders Together" (x=32, y=270)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 270; width: 588; height: 19
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Using Tags and Folders Together")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 291.5; width: 588
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Folders are a great way to organize your notes into broad areas like work or personal projects. Tags work well for more specific categories like #Hiring or #Taxes.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Adding Tags" (x=32, y=347)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 347; width: 588; height: 19
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Adding Tags")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 368.5; width: 588
            horizontalAlignment: Text.AlignLeft
            text: qsTr("• Type #, then a keyword to create or use a tag in your note.") + "\n" + qsTr("• Look out for tag suggestions as you type.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "The Tag Browser" (x=32, y=424)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 424; width: 588; height: 19
            horizontalAlignment: Text.AlignLeft
            text: qsTr("The Tag Browser")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 445.5; width: 588; height: 16
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Any tag you create is automatically added as a button in the tag browser.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
        }

        // Tag Browser preview card (x=32, y=477, 251.5×84, r=12, live only)
        Rectangle {
            visible: !sheet.matchNib
            anchors.left: parent.left; anchors.leftMargin: 32; y: 477; width: 251.5; height: 84; radius: 12
            color: sheet.dark ? "#1c1c1f" : "#ffffff"
            border.width: 1
            border.color: sheet.dark ? "#424246" : "#dbdbdc"

            // Row 1: grey pill, golden active # pill, compact # pill
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 12; y: 12; width: 72; height: 26; radius: 6
                color: sheet.dark ? "#35353a" : "#e8e8ea"
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 8; y: 9; width: 56; height: 8; radius: 4; color: sheet.dark ? "#54545c" : "#c7c7cb" }
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 90; y: 12; width: 91; height: 26; radius: 6
                color: sheet.dark ? "#e0af10" : "#e5b516"
                Text { anchors.left: parent.left; anchors.leftMargin: 7; y: 0; height: 26; text: "#"; color: "#ffffff"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 9; width: 62; height: 8; radius: 4; color: "#f3d879" }
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 187; y: 12; width: 52; height: 26; radius: 6
                color: sheet.dark ? "#35353a" : "#e8e8ea"
                Text { anchors.left: parent.left; anchors.leftMargin: 7; y: 0; height: 26; text: "#"; color: sheet.dark ? "#9898a0" : "#808088"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 9; width: 24; height: 8; radius: 4; color: sheet.dark ? "#54545c" : "#c7c7cb" }
            }

            // Row 2: 3 # pills
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 12; y: 45; width: 52; height: 26; radius: 6
                color: sheet.dark ? "#35353a" : "#e8e8ea"
                Text { anchors.left: parent.left; anchors.leftMargin: 7; y: 0; height: 26; text: "#"; color: sheet.dark ? "#9898a0" : "#808088"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 9; width: 24; height: 8; radius: 4; color: sheet.dark ? "#54545c" : "#c7c7cb" }
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 70; y: 45; width: 72; height: 26; radius: 6
                color: sheet.dark ? "#35353a" : "#e8e8ea"
                Text { anchors.left: parent.left; anchors.leftMargin: 7; y: 0; height: 26; text: "#"; color: sheet.dark ? "#9898a0" : "#808088"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 9; width: 44; height: 8; radius: 4; color: sheet.dark ? "#54545c" : "#c7c7cb" }
            }
            Rectangle {
                anchors.left: parent.left; anchors.leftMargin: 148; y: 45; width: 91; height: 26; radius: 6
                color: sheet.dark ? "#35353a" : "#e8e8ea"
                Text { anchors.left: parent.left; anchors.leftMargin: 7; y: 0; height: 26; text: "#"; color: sheet.dark ? "#9898a0" : "#808088"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
                Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; y: 9; width: 62; height: 8; radius: 4; color: sheet.dark ? "#54545c" : "#c7c7cb" }
            }
        }

        // Drag/drop instructions (x=32, y=577.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 577.5; width: 588
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Just click one or more tag buttons to view tagged notes across all of your folders.") + "\n\n" + qsTr("You can also use the browser to add tags to a note. Just drag and drop a note onto a tag button.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            lineHeight: 16; lineHeightMode: Text.FixedHeight; wrapMode: Text.WordWrap
        }

        // "Smart Folders" (x=32, y=649)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 649; width: 588; height: 19
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Smart Folders")
            color: sheet.headingInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 15; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 15 })
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 670.5; width: 588; height: 16
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Create custom Smart Folders to gather and view notes you have tagged.")
            color: sheet.bodyInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
            verticalAlignment: Text.AlignVCenter
        }

        // "Learn More…" link (x=32, y=702.5, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 32; y: 702.5; height: 16
            horizontalAlignment: Text.AlignLeft
            text: sheet.matchNib ? "Learn More..." : qsTr("Learn More…")
            color: sheet.linkBlue
            renderType: Text.NativeRendering
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 13 })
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

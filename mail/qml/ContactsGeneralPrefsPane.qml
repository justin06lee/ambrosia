import QtQuick
import Ambrosia

// Contacts.app General Preferences pane (ABGeneralPreferencesModule, 530x283).
// Pixel-matched against macOS 27.3 Contacts.app (ABGeneralPreferencesModule.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 530
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool firstNameFollowing: false
    property int sortByIndex: -1
    property int shortNameIndex: -1
    property bool preferNicknames: false
    property bool showSiriSuggestions: false
    property int addressFormatIndex: -1
    property int defaultAccountIndex: -1

    readonly property var sortByOptions: ["Last Name", "First Name"]
    readonly property var shortNameOptions: ["Full Name", "First Name & Last Initial", "First Initial & Last Name", "First Name Only", "Last Name Only"]
    readonly property var addressFormatOptions: ["United States", "United Kingdom", "Canada", "Japan", "Korea"]
    readonly property var defaultAccountOptions: ["iCloud", "On My Mac"]

    signal helpClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color chkText: dark ? "#e3e3e3" : "#343434"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"

    component PopupField: Rectangle {
        id: pop
        property string label: ""
        signal cycled()
        width: 334
        height: 24
        radius: 7
        color: root.btnFill

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: pop.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }

        Canvas {
            id: chev
            x: 314
            y: 4.5
            width: 12
            height: 15
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = ink;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
        }

        MouseArea { anchors.fill: parent; onClicked: pop.cycled() }
    }

    // Show First Name:
    Text {
        x: 16
        y: 17.5
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "Show First Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }

    Item {
        x: 148.5
        y: 17
        width: 142
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: !root.firstNameFollowing ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: !root.firstNameFollowing
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Before last name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.firstNameFollowing = false }
    }

    Item {
        x: 148.5
        y: 35
        width: 142
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 8
            color: root.firstNameFollowing ? root.checkActiveFill : root.checkFill

            Rectangle {
                visible: root.firstNameFollowing
                anchors.centerIn: parent
                width: 5
                height: 5
                radius: 2.5
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Following last name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.firstNameFollowing = true }
    }

    // Sort By:
    Text {
        x: 16
        y: 69.5
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "Sort By:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    PopupField {
        x: 148.5
        y: 65
        label: root.sortByIndex >= 0 ? root.sortByOptions[root.sortByIndex] : ""
        onCycled: root.sortByIndex = (root.sortByIndex + 1) % root.sortByOptions.length
    }

    // Short Name Format:
    Text {
        x: 16
        y: 108.5
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "Short Name Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    PopupField {
        x: 148.5
        y: 104
        label: root.shortNameIndex >= 0 ? root.shortNameOptions[root.shortNameIndex] : ""
        onCycled: root.shortNameIndex = (root.shortNameIndex + 1) % root.shortNameOptions.length
    }

    // Checkboxes
    Item {
        x: 148.5
        y: 143
        width: 130
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.preferNicknames ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.preferNicknames
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Prefer nicknames"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.preferNicknames = !root.preferNicknames }
    }

    Item {
        x: 148.5
        y: 174
        width: 160
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.showSiriSuggestions ? root.checkActiveFill : root.checkFill
            Text {
                visible: root.showSiriSuggestions
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.checkGlyph
            }
        }
        Text {
            x: 22
            y: 0.5
            text: "Show Siri Suggestions"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.chkText
        }
        MouseArea { anchors.fill: parent; onClicked: root.showSiriSuggestions = !root.showSiriSuggestions }
    }

    // Address Format:
    Text {
        x: 16
        y: 209.5
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "Address Format:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    PopupField {
        x: 148.5
        y: 205
        label: root.addressFormatIndex >= 0 ? root.addressFormatOptions[root.addressFormatIndex] : ""
        onCycled: root.addressFormatIndex = (root.addressFormatIndex + 1) % root.addressFormatOptions.length
    }

    // Default Account:
    Text {
        x: 16
        y: 248.5
        width: 124.5
        horizontalAlignment: Text.AlignRight
        text: "Default Account:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    PopupField {
        x: 148.5
        y: 244
        label: root.defaultAccountIndex >= 0 ? root.defaultAccountOptions[root.defaultAccountIndex] : ""
        onCycled: root.defaultAccountIndex = (root.defaultAccountIndex + 1) % root.defaultAccountOptions.length
    }

    // Help (?) circular button
    Rectangle {
        x: 498
        y: 244
        width: 24
        height: 24
        radius: 12
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 15 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.helpClicked() }
    }
}

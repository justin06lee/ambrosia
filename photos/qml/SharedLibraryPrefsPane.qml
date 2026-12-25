import QtQuick
import Ambrosia

// Photos Settings Shared Library preference pane, pixel-matched to macOS 27.3
// Photos' IPXSharedLibraryPreferences.nib (594×482 pt).
Rectangle {
    id: root

    implicitWidth: 594
    implicitHeight: 482
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string ownerSummary: "Shared Library"
    property string suggestedPeopleSummary: "No people selected"
    property bool suggestionsEnabled: true
    property bool deletionNotifications: true

    signal addParticipantsClicked()
    signal addOtherPeopleClicked()
    signal deleteSharedLibraryClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls
        ? "#017aff"
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")
    readonly property color dividerColor: dark ? "#474646" : "#eaeaea"

    component ShButton: Rectangle {
        property string label: ""
        signal clicked()
        x: 98; height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component ShCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 98; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    Text { x: 98; y: 20.5; width: 420; height: 16; text: root.ownerSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle { x: 20; y: 53.5; width: 554; height: 1; color: root.dividerColor }

    Text { x: 98; y: 73.5; width: 120; height: 16; text: "Participants:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    ShButton { y: 110; width: 124; label: "Add Participants"; onClicked: root.addParticipantsClicked() }
    Rectangle { x: 20; y: 151.5; width: 554; height: 1; color: root.dividerColor }

    ShCheck { y: 171; width: 220; label: "Shared Library Suggestions"; checked: root.suggestionsEnabled; onToggled: root.suggestionsEnabled = !root.suggestionsEnabled }
    Text { x: 98; y: 190.5; width: 376; height: 28; text: "Receive suggestions for photos and videos of selected people that you may want to add to the Shared Library."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap; renderType: Text.NativeRendering }
    Text { x: 98; y: 234.5; width: 220; height: 16; text: "Suggest Moments That Include:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Text { x: 98; y: 271; width: 402; height: 14; text: root.suggestedPeopleSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    ShButton { y: 293; width: 131.5; label: "Add Other People"; onClicked: root.addOtherPeopleClicked() }
    Rectangle { x: 20; y: 334.5; width: 554; height: 1; color: root.dividerColor }

    ShCheck { y: 354; width: 200; label: "Deletion Notifications"; checked: root.deletionNotifications; onToggled: root.deletionNotifications = !root.deletionNotifications }
    Text { x: 98; y: 373.5; width: 374; height: 28; text: "Receive regular notifications when other participants delete content you added."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap; renderType: Text.NativeRendering }
    Rectangle { x: 20; y: 418.5; width: 554; height: 1; color: root.dividerColor }

    ShButton { y: 438; width: 155.5; label: "Delete Shared Library"; onClicked: root.deleteSharedLibraryClicked() }
}

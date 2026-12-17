import QtQuick
import Ambrosia

// Photos Settings Shared Library preference pane, pixel-matched to macOS 26
// Photos' IPXSharedLibraryPreferences.nib (594×470 pt).
Rectangle {
    id: root

    implicitWidth: 594
    implicitHeight: 470
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string ownerSummary: "Shared Library"
    property string suggestedPeopleSummary: "No people selected"
    property bool suggestionsEnabled: true
    property bool deletionNotifications: true

    signal addParticipantsClicked()
    signal addOtherPeopleClicked()
    signal deleteSharedLibraryClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color dividerColor: Theme.dark ? "#393939" : "#dddddd"

    component ShButton: Rectangle {
        property string label: ""
        signal clicked()
        x: 98; height: 24; radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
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
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    Text { x: 98; y: 8; width: 420; height: 16; text: root.ownerSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle { x: 20; y: 41.5; width: 554; height: 1; color: root.dividerColor }

    Text { x: 98; y: 61; width: 120; height: 16; text: "Participants:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    ShButton { y: 98; width: 124; label: "Add Participants"; onClicked: root.addParticipantsClicked() }
    Rectangle { x: 20; y: 139.5; width: 554; height: 1; color: root.dividerColor }

    ShCheck { y: 159; width: 220; label: "Shared Library Suggestions"; checked: root.suggestionsEnabled; onToggled: root.suggestionsEnabled = !root.suggestionsEnabled }
    Text { x: 98; y: 178; width: 379; height: 28; text: "Receive suggestions for photos and videos of selected people that you may want to add to the Shared Library."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap }
    Text { x: 98; y: 222; width: 220; height: 16; text: "Suggest Moments That Include:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Text { x: 98; y: 259; width: 402; height: 14; text: root.suggestedPeopleSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    ShButton { y: 281; width: 131.5; label: "Add Other People"; onClicked: root.addOtherPeopleClicked() }
    Rectangle { x: 20; y: 322.5; width: 554; height: 1; color: root.dividerColor }

    ShCheck { y: 342; width: 200; label: "Deletion Notifications"; checked: root.deletionNotifications; onToggled: root.deletionNotifications = !root.deletionNotifications }
    Text { x: 98; y: 361; width: 402; height: 28; text: "Receive regular notifications when other participants delete content you added."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap }
    Rectangle { x: 20; y: 406.5; width: 554; height: 1; color: root.dividerColor }

    ShButton { y: 426; width: 155.5; label: "Delete Shared Library"; onClicked: root.deleteSharedLibraryClicked() }
}

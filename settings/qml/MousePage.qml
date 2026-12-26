import QtQuick
import Ambrosia
import Settings

// Mouse, laid out as macOS 26's (not photographed: the Mac here has no
// mouse): tracking speed, natural scrolling, the secondary click's side,
// double-click and scrolling speed, and Advanced…'s pointer acceleration.
// Every mouse is set alike, through KWin, which keeps it.
Page {
    id: page

    Component.onCompleted: Mouse.read()

    Box {
        FormRow {
            height: 50
            firstLine: Look.sliderKnobHeight
            label: qsTr("Tracking speed")
            Slider {
                y: -1
                trackWidth: 246.5
                ticks: 10
                captions: [qsTr("Slow"), qsTr("Fast")]
                value: Mouse.speed
                onMoved: (value) => Mouse.speed = value
            }
        }
        FormRow {
            firstLine: Look.switchHeight
            label: qsTr("Natural scrolling")
            description: qsTr("Content tracks finger movement")
            Switch {
                checked: Mouse.naturalScroll
                onToggled: Mouse.naturalScroll = !checked
            }
        }
        FormRow {
            contentOffset: -0.5
            label: qsTr("Secondary click")
            PopUpButton {
                items: [
                    { text: qsTr("Click Right Side"), value: false },
                    { text: qsTr("Click Left Side"), value: true },
                ]
                current: Mouse.leftHanded
                onChosen: (value) => Mouse.leftHanded = value
            }
        }
        FormRow {
            height: 50
            firstLine: Look.sliderKnobHeight
            label: qsTr("Double-Click Speed")
            Slider {
                y: -1
                trackWidth: 246.5
                ticks: 11
                captions: [qsTr("Slow"), qsTr("Fast")]
                value: Mouse.doubleClick
                onMoved: (value) => Mouse.doubleClick = value
            }
        }
        FormRow {
            height: 50
            firstLine: Look.sliderKnobHeight
            label: qsTr("Scrolling Speed")
            Slider {
                y: -1
                trackWidth: 246.5
                ticks: 8
                captions: [qsTr("Slow"), qsTr("Fast")]
                value: Mouse.scrollSpeed
                onMoved: (value) => Mouse.scrollSpeed = value
            }
        }
    }
    Item {
        width: parent.width
        height: Look.popupHeight + 10
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10
            PushButton {
                onWindow: true
                text: qsTr("Advanced…")
                onClicked: advanced.open = true
            }
            PushButton {
                onWindow: true
                text: qsTr("Set Up Bluetooth Mouse…")
                onClicked: page.settings.choose("bluetooth")
            }
            HelpButton {}
        }
    }

    Sheet {
        id: advanced
        settings: page.settings
        sheetWidth: 440
        below: 24
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Pointer acceleration")
                description: qsTr("The faster you move the mouse, the farther the pointer goes.")
                Switch {
                    checked: Mouse.acceleration
                    onToggled: Mouse.acceleration = !checked
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: advanced.accepted()
            }
        ]
    }
}

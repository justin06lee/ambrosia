import QtQuick
import Ambrosia
import Settings

// Focus, as macOS 26 System Settings lays it out: Do Not Disturb, Reduce
// Interruptions, and Sleep rows with chevrons (clicking opens the Focus detail
// sheet where Do Not Disturb can be toggled), Add Focus…, Share across devices,
// Focus status, and the Help button.
Page {
    id: page

    readonly property bool dndOn: Preferences.all.doNotDisturb ?? false
    readonly property bool shareAcrossDevices: Preferences.all.focusShareAcrossDevices ?? true
    readonly property bool focusStatusOn: Preferences.all.focusStatus ?? true

    component FocusRow: Item {
        id: row
        property string name
        property string glyph
        property string tint
        property string badge: ""
        signal clicked()

        width: parent.width
        height: 52

        PaneIcon {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            size: 28
            glyph: row.glyph
            tint: row.tint
        }
        Label {
            x: 48
            anchors.verticalCenter: parent.verticalCenter
            text: row.name
        }
        Label {
            visible: row.badge !== ""
            x: rowChevron.x - width - 6
            anchors.verticalCenter: parent.verticalCenter
            text: row.badge
            color: Theme.color.label.secondary
        }
        Glyph {
            id: rowChevron
            x: parent.width - Look.chevronRight - width + 3
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronRight"
            size: 12
            color: Theme.color.label.tertiary
        }
        MouseArea {
            anchors.fill: parent
            onClicked: row.clicked()
        }
    }

    Box {
        FocusRow {
            name: qsTr("Do Not Disturb")
            glyph: "focus"
            tint: "indigo"
            badge: page.dndOn ? qsTr("On") : ""
            onClicked: focusSheet.openFor("dnd", qsTr("Do Not Disturb"))
        }
        FocusRow {
            name: qsTr("Reduce Interruptions")
            glyph: "sparkles"
            tint: "purple"
            onClicked: focusSheet.openFor("reduce", qsTr("Reduce Interruptions"))
        }
        FocusRow {
            name: qsTr("Sleep")
            glyph: "bed"
            tint: "teal"
            onClicked: focusSheet.openFor("sleep", qsTr("Sleep"))
        }
    }

    Item {
        width: Look.boxWidth
        height: 24
        PushButton {
            anchors.right: parent.right
            text: qsTr("Add Focus…")
            onWindow: true
            onClicked: focusSheet.openFor("custom", qsTr("Custom Focus"))
        }
    }

    Box {
        FormRow {
            height: 66
            firstLine: Look.switchHeight
            label: qsTr("Share across devices")
            description: qsTr("Focus is shared across your devices, and turning one on for this device will turn it on for all of them.")
            Switch {
                checked: page.shareAcrossDevices
                onToggled: Preferences.set("focusShareAcrossDevices", !page.shareAcrossDevices)
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 68
            Label {
                x: Look.boxPadding
                y: 11
                text: qsTr("Focus status")
            }
            Label {
                x: Look.boxPadding
                y: 31
                width: parent.width - 70
                style: Theme.text.caption
                color: Theme.color.label.secondary
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                text: qsTr("When you give an app permission, it can share that you have notifications silenced when using Focus.")
            }
            Label {
                x: statusChevron.x - width - 6
                y: 11
                text: page.focusStatusOn ? qsTr("On") : qsTr("Off")
                color: Theme.color.label.secondary
            }
            Glyph {
                id: statusChevron
                x: parent.width - Look.chevronRight - width + 3
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: 12
                color: Theme.color.label.tertiary
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Preferences.set("focusStatus", !page.focusStatusOn)
            }
        }
    }

    Item {
        width: Look.boxWidth
        height: 36
        HelpButton {
            anchors.right: parent.right
            y: 10
            onClicked: {}
        }
    }

    Sheet {
        id: focusSheet
        settings: page.settings
        sheetWidth: 420
        property string kind: "dnd"
        property string titleText: qsTr("Do Not Disturb")
        function openFor(k, t) {
            kind = k;
            titleText = t;
            open = true;
        }
        onAccepted: close()
        Box {
            width: parent.width
            FormRow {
                label: focusSheet.titleText
                description: qsTr("Holds back notifications, except urgent ones.")
                firstLine: Look.switchHeight
                Switch {
                    checked: page.dndOn
                    onToggled: Preferences.set("doNotDisturb", !page.dndOn)
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Done")
                primary: true
                onClicked: focusSheet.close()
            }
        ]
    }
}

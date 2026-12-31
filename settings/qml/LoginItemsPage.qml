import QtQuick
import Ambrosia
import Settings

// General › Login Items: Open at Login list + Background App Activity toggles,
// as macOS 26 System Settings lays it out.
Page {
    id: page

    property var shownBg: null

    Column {
        width: Look.boxWidth
        spacing: 2
        SectionHeading {
            first: true
            text: qsTr("Open at Login")
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            width: parent.width - 2 * Look.boxPadding
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("These items will open automatically when you log in.")
        }
    }
    PickList {
        title: qsTr("Item")
        column: qsTr("Kind")
        detail: qsTr("Application")
        minRows: 2
        bottomPad: 20
        items: LoginItems.items
        onAddRequested: chooser.open = true
        onRemoveRequested: (value) => LoginItems.remove(value)
    }

    Column {
        width: Look.boxWidth
        spacing: 2
        SectionHeading {
            text: qsTr("Background App Activity")
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            width: parent.width - 2 * Look.boxPadding
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("These apps can automatically run in the background to do things like sync data and check for updates.")
        }
    }

    Box {
        Item {
            visible: (LoginItems.background ?? []).length === 0
            width: parent.width
            height: 42
            Label {
                anchors.centerIn: parent
                text: qsTr("No background items")
                color: Theme.color.label.secondary
            }
        }
        Repeater {
            model: LoginItems.background ?? []
            Item {
                id: bgRow
                required property var modelData
                width: parent ? parent.width : Look.boxWidth
                height: 52
                PaneIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: 12.5
                    anchors.verticalCenter: parent.verticalCenter
                    size: Look.largeRowIcon
                    glyph: "general"
                    tint: "black"
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 48
                    anchors.right: bgInfo.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Label {
                        width: parent.width
                        elide: Text.ElideRight
                        text: bgRow.modelData.name
                    }
                    Row {
                        spacing: 5
                        Rectangle {
                            visible: bgRow.modelData.running === true
                            width: 6
                            height: 6
                            radius: 3
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#28cd41"
                        }
                        Label {
                            style: Theme.text.caption
                            color: Theme.color.label.secondary
                            text: bgRow.modelData.status
                        }
                    }
                }
                InfoButton {
                    id: bgInfo
                    anchors.right: bgSwitch.left
                    anchors.rightMargin: 10
                    y: 11
                    onClicked: {
                        page.shownBg = bgRow.modelData;
                        bgSheet.open = true;
                    }
                }
                Switch {
                    id: bgSwitch
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding
                    y: 10
                    checked: bgRow.modelData.enabled === true
                    onToggled: LoginItems.setBackground(bgRow.modelData.id, !checked)
                }
            }
        }
    }

    Column {
        width: Look.boxWidth
        spacing: 2
        SectionHeading {
            text: qsTr("Extensions")
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Look.boxPadding
            width: parent.width - 2 * Look.boxPadding
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: qsTr("Manage Quick Actions shown in Files contextual menus and previews.")
        }
    }

    Box {
        Item {
            width: parent ? parent.width : Look.boxWidth
            height: 44
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 12.5
                anchors.verticalCenter: parent.verticalCenter
                size: Look.largeRowIcon
                glyph: "general"
                tint: "blue"
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: qaInfo.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    text: qsTr("Quick Actions")
                }
                Label {
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: {
                        const actions = LoginItems.quickActions ?? [];
                        let n = 0;
                        for (let i = 0; i < actions.length; ++i)
                            if (actions[i].enabled) ++n;
                        return qsTr("%1 of %2 enabled in Files").arg(n).arg(actions.length);
                    }
                }
            }
            InfoButton {
                id: qaInfo
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                onClicked: qaSheet.open = true
            }
        }
    }

    ChooserSheet {
        id: chooser
        settings: page.settings
        title: qsTr("Select an app to open at login")
        items: LoginItems.apps
        onPicked: (value) => LoginItems.add(value)
    }

    Sheet {
        id: bgSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: page.shownBg?.name ?? ""
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Service")
                value: page.shownBg?.id ?? ""
            }
            FormRow {
                label: qsTr("Status")
                value: page.shownBg?.status ?? ""
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: bgSheet.accepted()
            }
        ]
    }

    Sheet {
        id: qaSheet
        settings: page.settings
        sheetWidth: 360
        below: 20
        onAccepted: close()
        Label {
            font.weight: 600
            text: qsTr("Quick Actions")
        }
        Box {
            width: parent.width
            Repeater {
                model: LoginItems.quickActions ?? []
                Item {
                    id: qaRow
                    required property var modelData
                    width: parent ? parent.width : 320
                    height: 36
                    CheckBox {
                        anchors.left: parent.left
                        anchors.leftMargin: Look.boxPadding
                        anchors.verticalCenter: parent.verticalCenter
                        text: qaRow.modelData.label
                        checked: qaRow.modelData.enabled === true
                        onToggled: LoginItems.setQuickActionEnabled(qaRow.modelData.id, !checked)
                    }
                }
            }
        }
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: qaSheet.accepted()
            }
        ]
    }
}

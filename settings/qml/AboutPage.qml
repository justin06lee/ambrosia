import QtQuick
import Ambrosia
import Settings

// General › About: the computer's picture, model and maker; its name (which
// can be changed here), processor, memory and graphics; the system and its
// version; the displays; the system volume; and System Report…, as System
// Settings lays them out. A Mac's serial number and AppleCare have no
// counterpart and are left out.
Page {
    id: page
    topPad: 0

    property bool showBuild: false
    property bool copiedSpecs: false
    Timer {
        id: copiedTimer
        interval: 1500
        onTriggered: page.copiedSpecs = false
    }

    Component.onCompleted: About.refresh()

    // The computer, centred: its picture 10 under the toolbar, the model
    // under it and the maker under that.
    Item {
        width: Look.boxWidth
        height: 197

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            width: 128
            height: 128
            sourceSize: Qt.size(256, 256)
            source: "qrc:/qt/qml/Settings/art/" + (About.laptop ? "laptop" : "desktop") + ".svg"
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 144
            text: About.model
            textFormat: Text.PlainText
            style: Theme.text.largeTitle
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 177
            visible: About.maker !== ""
            text: About.maker
            textFormat: Text.PlainText
            style: Theme.text.caption
            color: Theme.color.label.secondary
        }
    }

    Box {
        FormRow {
            label: qsTr("Name")
            NameField {
                width: 360
                value: About.computerName
                onCommitted: (text) => About.setComputerName(text)
            }
        }
        FormRow { label: qsTr("Processor"); value: About.chip; visible: About.chip !== "" }
        FormRow { label: qsTr("Memory"); value: About.memory; visible: About.memory !== "" }
        FormRow {
            label: qsTr("Graphics")
            value: About.graphics.join(", ")
            visible: About.graphics.length > 0
        }
    }

    SectionHeading { text: About.systemName }
    Box {
        Item {
            width: parent.width
            height: 52
            Image {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                sourceSize: Qt.size(64, 64)
                visible: About.logoIcon !== ""
                // The system's logo, which ambrosia-desktop installs.
                source: About.logoIcon
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 42
                anchors.verticalCenter: parent.verticalCenter
                text: About.systemName
            }
            Label {
                id: versionLabel
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                visible: About.systemVersion !== ""
                activeFocusOnTab: visible
                Accessible.role: Accessible.Button
                Accessible.name: text
                Keys.onSpacePressed: (event) => { page.showBuild = !page.showBuild; event.accepted = true; }
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } page.showBuild = !page.showBuild; event.accepted = true; }
                Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } page.showBuild = !page.showBuild; event.accepted = true; }
                text: page.showBuild
                    ? (qsTr("Version %1").arg(About.systemVersion) + " (" + About.kernelVersion + ")")
                    : qsTr("Version %1").arg(About.systemVersion)
                color: Theme.color.label.secondary
                Rectangle {
                    visible: versionLabel.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: 4
                    color: "transparent"
                    border.width: 2
                    border.color: Look.focusRing
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.showBuild = !page.showBuild
                }
            }
        }
    }

    SectionHeading { text: qsTr("Displays") }
    Box {
        Repeater {
            model: About.displays
            Item {
                id: display
                required property var modelData
                width: parent.width
                height: 52
                Image {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    sourceSize: Qt.size(64, 64)
                    source: "qrc:/qt/qml/Settings/art/" + ((display.modelData.builtIn || display.modelData.name === "Built-in Display") ? "laptop" : "desktop") + ".svg"
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding + 42
                    anchors.right: detail.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: display.modelData.name
                    textFormat: Text.PlainText
                }
                Label {
                    id: detail
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    text: display.modelData.detail
                    color: Theme.color.label.secondary
                }
            }
        }
        FormRow {
            visible: Panes.available(Panes.find("displays"))
            PushButton {
                text: qsTr("Display Settings…")
                onClicked: page.settings.choose("displays")
            }
        }
    }

    SectionHeading { text: qsTr("Storage") }
    Box {
        Item {
            width: parent.width
            height: 52
            Image {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                sourceSize: Qt.size(64, 64)
                source: "qrc:/qt/qml/Settings/art/drive.svg"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 42
                anchors.verticalCenter: parent.verticalCenter
                text: About.volumeName
                textFormat: Text.PlainText
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: About.volumeSpace
                color: Theme.color.label.secondary
            }
        }
        FormRow {
            PushButton {
                text: qsTr("Storage Settings…")
                onClicked: page.settings.choose("storage")
            }
        }
    }

    // System Report & Copy Specs.
    Item {
        width: Look.boxWidth
        height: Look.popupHeight + Look.boxGap
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Look.boxGap
            spacing: 10
            PushButton {
                visible: App.has("kinfocenter")
                text: qsTr("System Report…")
                onClicked: App.run("kinfocenter")
            }
            PushButton {
                text: page.copiedSpecs ? qsTr("Copied") : qsTr("Copy Specs")
                onClicked: {
                    About.copySummary();
                    page.copiedSpecs = true;
                    copiedTimer.restart();
                }
            }
        }
    }
}

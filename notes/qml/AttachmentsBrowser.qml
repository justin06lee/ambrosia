import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Notes
import "notes.mjs" as Logic

// macOS 27 Notes Attachments Browser (View ▸ Show Attachments Browser, ⌘3):
// tabbed grid across all unlocked, non-deleted notes for Photos & Videos,
// Documents, and Links. Clicking Show in Note jumps directly to the note.
Item {
    id: browser

    required property var window
    property string tab: "photos" // "photos" | "documents" | "links"

    readonly property var collected: visible ? Logic.collectAttachments(window.rows) : ({ photos: [], documents: [], links: [] })
    readonly property var currentItems: tab === "photos" ? collected.photos
                                      : tab === "documents" ? collected.documents
                                      : collected.links

    Rectangle {
        anchors.fill: parent
        color: Look.noteFill
    }

    // Header segmented tab bar + Done button
    Item {
        id: header
        width: parent.width
        height: 48

        Rectangle {
            anchors.centerIn: parent
            width: tabRow.implicitWidth + 8
            height: 30
            radius: 15
            color: Look.capsule
            border.width: 0.5
            border.color: Look.capsuleRim

            Row {
                id: tabRow
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    model: [
                        { key: "photos", label: qsTr("Photos (%1)").arg(browser.collected.photos.length) },
                        { key: "documents", label: qsTr("Documents (%1)").arg(browser.collected.documents.length) },
                        { key: "links", label: qsTr("Links (%1)").arg(browser.collected.links.length) }
                    ]
                    Rectangle {
                        id: tabBtn
                        required property var modelData
                        readonly property bool active: browser.tab === modelData.key
                        width: tabTxt.implicitWidth + 20
                        height: 24
                        radius: 12
                        color: active ? Look.tint : "transparent"
                        activeFocusOnTab: true
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.label
                        Accessible.checked: active
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                browser.tab = tabBtn.modelData.key;
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: tabBtn.activeFocus && tabBtn.focusReason === Qt.TabFocusReason
                            anchors.fill: parent; anchors.margins: -2
                            radius: 14; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                        }
                        Label {
                            id: tabTxt
                            anchors.centerIn: parent
                            text: tabBtn.modelData.label
                            font.pixelSize: 12
                            font.weight: tabBtn.active ? Font.DemiBold : Font.Medium
                            color: tabBtn.active ? "#1c1c1e" : Look.title
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: browser.tab = tabBtn.modelData.key
                        }
                    }
                }
            }
        }

        Rectangle {
            id: doneBtn
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            width: doneLbl.implicitWidth + 20
            height: 26
            radius: 13
            color: Look.capsule
            border.width: 0.5
            border.color: Look.capsuleRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Done")
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    browser.window.setViewMode("list");
                    event.accepted = true;
                }
            }
            Rectangle {
                visible: doneBtn.activeFocus && doneBtn.focusReason === Qt.TabFocusReason
                anchors.fill: parent; anchors.margins: -2
                radius: 15; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
            }
            Label {
                id: doneLbl
                anchors.centerIn: parent
                text: qsTr("Done")
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Look.title
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: browser.window.setViewMode("list")
            }
        }

        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1
            color: Look.divider
        }
    }

    Label {
        anchors.centerIn: parent
        visible: browser.currentItems.length === 0
        text: browser.tab === "photos" ? qsTr("No Photos or Videos")
            : browser.tab === "documents" ? qsTr("No Document Attachments")
            : qsTr("No Web Links")
        font.pixelSize: 16
        color: Look.subtitle
    }

    Flickable {
        id: flick
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: parent.bottom }
        contentWidth: width
        contentHeight: flowGrid.implicitHeight + 40
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        Flow {
            id: flowGrid
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 16
            spacing: 14

            Repeater {
                model: browser.currentItems
                Rectangle {
                    id: card
                    required property var modelData
                    width: browser.tab === "photos" ? 168 : 236
                    height: browser.tab === "photos" ? 168 : 88
                    radius: 12
                    color: Look.sidebarFill
                    border.width: 0.5
                    border.color: cardMa.containsMouse ? Look.tint : Look.hairline
                    clip: true

                    // Photo card
                    Item {
                        visible: browser.tab === "photos"
                        anchors.fill: parent
                        Image {
                            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: photoCaption.top }
                            source: browser.tab === "photos" ? Places.url(Store.attachments + "/" + card.modelData.name) : ""
                            sourceSize: Qt.size(360, 260)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            mipmap: true
                        }
                        Rectangle {
                            id: photoCaption
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 36
                            color: Look.sidebarFill
                            Column {
                                anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 4 }
                                spacing: 1
                                Label {
                                    width: parent.width
                                    text: card.modelData.displayName || ""
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                    color: Look.title
                                    elide: Text.ElideMiddle
                                }
                                Label {
                                    width: parent.width
                                    text: card.modelData.noteTitle || ""
                                    font.pixelSize: 10
                                    color: Look.subtitle
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }

                    // Document / Link card
                    Column {
                        visible: browser.tab !== "photos"
                        anchors { fill: parent; margins: 12 }
                        spacing: 4
                        Label {
                            width: parent.width
                            text: browser.tab === "documents" ? (card.modelData.displayName || "") : (card.modelData.host || card.modelData.url || "")
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: Look.title
                            elide: Text.ElideMiddle
                        }
                        Label {
                            width: parent.width
                            text: browser.tab === "documents" ? qsTr("From: %1").arg(card.modelData.noteTitle || qsTr("Note")) : (card.modelData.url || "")
                            font.pixelSize: 11
                            color: browser.tab === "links" ? Look.tint : Look.subtitle
                            elide: Text.ElideRight
                        }
                        Item {
                            width: parent.width
                            height: 20
                            Label {
                                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                width: parent.width - showNoteLbl.implicitWidth - 10
                                visible: browser.tab === "links"
                                text: card.modelData.noteTitle || ""
                                font.pixelSize: 10
                                color: Look.subtitle
                                elide: Text.ElideRight
                            }
                            Label {
                                id: showNoteLbl
                                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                text: qsTr("Show in Note")
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                color: Look.tint
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: browser.window.openFromGallery(card.modelData.noteKey)
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: cardMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        z: -1
                        onClicked: {
                            if (browser.tab === "links") {
                                if (Logic.isSafeExternalUrl(card.modelData.url))
                                    Qt.openUrlExternally(card.modelData.url);
                            } else {
                                App.openFile(Store.attachments + "/" + card.modelData.name);
                            }
                        }
                        onDoubleClicked: browser.window.openFromGallery(card.modelData.noteKey)
                    }
                }
            }
        }
    }
}

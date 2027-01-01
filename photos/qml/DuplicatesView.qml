import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Photos

// macOS Photos "Duplicates" grouped review & merge surface: shows each exact
// or visually matched cluster side by side with resolution, file size, a
// "Best Quality" marker on the kept copy, per-group "Merge N Items", and a
// header "Merge All" action that combines favorites, titles, captions,
// keywords, edits, and albums before moving redundant copies to the Trash.
Item {
    id: view
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property var shelf: null
    property bool dark: Theme.dark
    property var groups: {
        if (typeof Library !== "undefined" && Library && Library.duplicateGroups !== undefined) {
            Library.revision;
            return Library.duplicateGroups;
        }
        return [];
    }

    signal mergeGroupRequested(string key)
    signal mergeAllRequested()
    signal openPhotoRequested(string path)

    readonly property color cardFill: dark ? "#2b2a2a" : "#f7f7f8"
    readonly property color cardBorder: dark ? "#3f3e3e" : "#e5e5e7"
    readonly property color wellFill: dark ? "#1f1e1e" : "#ececee"
    readonly property color labelPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color labelSecondary: dark ? "#a8a7a7" : "#5e5e62"
    readonly property color btnFill: dark ? "#3a3939" : "#e8e8ea"
    readonly property color btnHover: dark ? "#464545" : "#dcdce0"

    readonly property int totalExtras: {
        let sum = 0;
        for (let i = 0; i < groups.length; ++i)
            sum += Math.max(0, (groups[i].count ?? 0) - 1);
        return sum;
    }
    readonly property real totalSavedBytes: {
        let sum = 0;
        for (let i = 0; i < groups.length; ++i)
            sum += Number(groups[i].savedBytes ?? 0);
        return sum;
    }

    function formatBytes(bytes) {
        const b = Number(bytes ?? 0);
        if (b >= 1024 * 1024 * 1024)
            return qsTr("%1 GB").arg((b / (1024 * 1024 * 1024)).toFixed(2));
        if (b >= 1024 * 1024)
            return qsTr("%1 MB").arg((b / (1024 * 1024)).toFixed(1));
        if (b >= 1024)
            return qsTr("%1 KB").arg(Math.round(b / 1024));
        return qsTr("%1 B").arg(b);
    }

    function formatDate(ms) {
        const t = Number(ms ?? 0);
        if (t <= 0)
            return qsTr("Duplicate Group");
        const d = new Date(t);
        const months = [qsTr("Jan"), qsTr("Feb"), qsTr("Mar"), qsTr("Apr"), qsTr("May"), qsTr("Jun"), qsTr("Jul"), qsTr("Aug"), qsTr("Sep"), qsTr("Oct"), qsTr("Nov"), qsTr("Dec")];
        return qsTr("%1 %2, %3").arg(months[d.getMonth()]).arg(d.getDate()).arg(d.getFullYear());
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: Math.max(height, stack.height + 124)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Duplicate photos")
        Controls.ScrollBar.vertical: Controls.ScrollBar { policy: Controls.ScrollBar.AsNeeded }

        Column {
            id: stack
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            y: 96
            spacing: 16

            // Summary header banner with "Merge All" button.
            Rectangle {
                visible: view.groups.length > 0
                width: parent.width
                height: summaryRow.implicitHeight + 24
                radius: 12
                color: view.cardFill
                border.width: 1
                border.color: view.cardBorder

                Row {
                    id: summaryRow
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 14

                    Column {
                        width: parent.width - mergeAllBtn.width - 14
                        spacing: 3
                        Text {
                            width: parent.width
                            text: view.groups.length === 1
                                ? qsTr("1 Duplicate Group · Save %1").arg(view.formatBytes(view.totalSavedBytes))
                                : qsTr("%1 Duplicate Groups · Save %2").arg(view.groups.length).arg(view.formatBytes(view.totalSavedBytes))
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: view.labelPrimary
                        }
                        Text {
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: qsTr("Merging keeps the highest quality version and combines favorites, titles, captions, keywords, edits, and albums before moving extra copies to the Trash.")
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: view.labelSecondary
                        }
                    }

                    Rectangle {
                        id: mergeAllBtn
                        anchors.verticalCenter: parent.verticalCenter
                        width: mergeAllText.implicitWidth + 24
                        height: 28
                        radius: 14
                        color: mergeAllMouse.containsMouse ? Qt.lighter(Theme.accent.bg, 1.08) : Theme.accent.bg
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: mergeAllText.text
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                view.mergeAllRequested();
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: mergeAllBtn.activeFocus && mergeAllBtn.focusReason === Qt.TabFocusReason
                            anchors.fill: parent; anchors.margins: -2
                            radius: 16; color: "transparent"; border.width: 2; border.color: Theme.accent.bg
                        }
                        Text {
                            id: mergeAllText
                            anchors.centerIn: parent
                            text: qsTr("Merge All (%1)").arg(view.totalExtras)
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: "#ffffff"
                        }
                        MouseArea {
                            id: mergeAllMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: view.mergeAllRequested()
                        }
                    }
                }
            }

            // Per-cluster cards (gated on visible so hidden DuplicatesView never instantiates thousands of cards on startup).
            Repeater {
                model: view.visible ? view.groups : []

                Rectangle {
                    id: card
                    required property var modelData
                    readonly property var items: modelData.items ?? []

                    width: stack.width
                    height: cardBody.implicitHeight + 24
                    radius: 12
                    color: view.cardFill
                    border.width: 1
                    border.color: view.cardBorder

                    Column {
                        id: cardBody
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 12
                        spacing: 10

                        // Group header row
                        Item {
                            width: parent.width
                            height: 26

                            Row {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 8
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: view.formatDate(card.modelData.taken)
                                    font.family: Theme.uiFont
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                    color: view.labelPrimary
                                }
                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    height: 18
                                    width: kindLabel.implicitWidth + 12
                                    radius: 9
                                    color: view.btnFill
                                    Text {
                                        id: kindLabel
                                        anchors.centerIn: parent
                                        text: card.modelData.exact ? qsTr("Exact Copy") : qsTr("Similar")
                                        font.family: Theme.uiFont
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
                                        color: view.labelSecondary
                                    }
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: qsTr("%1 Items · Save %2").arg(card.modelData.count ?? 0).arg(view.formatBytes(card.modelData.savedBytes))
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    color: view.labelSecondary
                                }
                            }

                            Rectangle {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: mergeBtnLabel.implicitWidth + 20
                                height: 24
                                radius: 12
                                color: mergeBtnMouse.containsMouse ? view.btnHover : view.btnFill
                                Text {
                                    id: mergeBtnLabel
                                    anchors.centerIn: parent
                                    text: qsTr("Merge %1 Items").arg(card.modelData.count ?? 2)
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: Theme.accent.bg
                                }
                                MouseArea {
                                    id: mergeBtnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: view.mergeGroupRequested(card.modelData.key)
                                }
                            }
                        }

                        // Side-by-side duplicate thumbnails
                        Flow {
                            width: parent.width
                            spacing: 12

                            Repeater {
                                model: view.visible ? card.items : []

                                Item {
                                    id: tile
                                    required property var modelData
                                    width: 148
                                    height: 170

                                    Column {
                                        anchors.fill: parent
                                        spacing: 5

                                        Rectangle {
                                            width: 148
                                            height: 122
                                            radius: 8
                                            color: view.wellFill
                                            border.width: tile.modelData.isBest ? 1.5 : 1
                                            border.color: tile.modelData.isBest ? Theme.accent.bg : view.cardBorder
                                            clip: true

                                            Image {
                                                anchors.fill: parent
                                                anchors.margins: 1
                                                source: !view.visible ? "" : (tile.modelData.previewUrl
                                                    ? tile.modelData.previewUrl
                                                    : (tile.modelData.key ? "image://photo/256/" + tile.modelData.key : ""))
                                                sourceSize: Qt.size(296, 244)
                                                fillMode: Image.PreserveAspectCrop
                                                asynchronous: true
                                                cache: true
                                            }

                                            // Fallback monogram when rendered without live image://thumb provider
                                            Rectangle {
                                                visible: !tile.modelData.previewUrl && !tile.modelData.key
                                                anchors.centerIn: parent
                                                width: 48; height: 36; radius: 6
                                                color: view.dark ? "#353434" : "#dadade"
                                            }

                                            Rectangle {
                                                visible: Boolean(tile.modelData.isBest)
                                                anchors.left: parent.left
                                                anchors.leftMargin: 6
                                                y: 6
                                                height: 18
                                                width: bestTxt.implicitWidth + 10
                                                radius: 9
                                                color: Theme.accent.bg
                                                Text {
                                                    id: bestTxt
                                                    anchors.centerIn: parent
                                                    text: qsTr("Keep")
                                                    font.family: Theme.uiFont
                                                    font.pixelSize: 10
                                                    font.weight: Font.DemiBold
                                                    color: "#ffffff"
                                                }
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onDoubleClicked: view.openPhotoRequested(tile.modelData.path ?? "")
                                            }
                                        }

                                        Text {
                                            width: parent.width
                                            elide: Text.ElideMiddle
                                            text: tile.modelData.name ?? ""
                                            textFormat: Text.PlainText
                                            font.family: Theme.uiFont
                                            font.pixelSize: 12
                                            font.weight: Font.Medium
                                            color: view.labelPrimary
                                        }

                                        Text {
                                            width: parent.width
                                            elide: Text.ElideRight
                                            text: ((tile.modelData.width ?? 0) > 0 && (tile.modelData.height ?? 0) > 0
                                                   ? tile.modelData.width + " × " + tile.modelData.height + " · "
                                                   : "") + view.formatBytes(tile.modelData.size)
                                            font.family: Theme.uiFont
                                            font.pixelSize: 11
                                            color: view.labelSecondary
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

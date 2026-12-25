import QtQuick
import Ambrosia

// Under the toolbar while searching, Finder's two rows: where to search
// ("Search: This Computer “Folder”", the chosen one on a pill) and the Kind
// criterion ("Kind is Any").
Item {
    id: bar

    required property var finder
    readonly property bool hasFolder: finder.searchFolder.toString().startsWith("file:")
    readonly property string folderName: {
        const raw = finder.searchFolder.toString().replace(/\/+$/, "");
        let s = raw;
        try { s = decodeURIComponent(raw); } catch (e) {}
        return s.slice(s.lastIndexOf("/") + 1) || "/";
    }

    height: 2 * Finder.scopeRow

    Rectangle {
        width: bar.width
        height: Finder.scopeRow
        color: Finder.dark ? "#272423" : "#ffffff"
    }
    Rectangle {
        y: Finder.scopeRow
        width: bar.width
        height: Finder.scopeRow
        color: Finder.listHeaderFill
    }
    Rectangle {
        y: 2 * Finder.scopeRow - 0.5
        width: bar.width
        height: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
        color: Finder.scopeRule
    }

    Row {
        x: Finder.scopeLabelX
        height: Finder.scopeRow
        spacing: 6
        Label {
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 1
            text: "Search:"
            font.pixelSize: 12
            font.letterSpacing: Theme.trackingFor(12)
            font.weight: 700
            color: Finder.listSecondaryInk
        }
        Repeater {
            model: [
                { scope: "computer", name: "This Computer", shown: true },
                { scope: "folder", name: "“" + bar.folderName + "”", shown: bar.hasFolder },
            ]
            Rectangle {
                id: scope
                required property var modelData
                readonly property bool chosen: bar.finder.searchScope === modelData.scope
                visible: modelData.shown
                anchors.verticalCenter: parent.verticalCenter
                width: name.implicitWidth + 22
                height: Finder.scopePill
                radius: 5
                color: chosen ? Finder.scopePillFill : "transparent"
                border.width: (Theme.increaseContrast || Theme.showBorders) && chosen ? 1 : 0
                border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
                activeFocusOnTab: visible
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.name
                Accessible.checked: chosen
                Keys.onSpacePressed: (event) => { bar.finder.setSearchScope(scope.modelData.scope); event.accepted = true; }
                Keys.onReturnPressed: (event) => { bar.finder.setSearchScope(scope.modelData.scope); event.accepted = true; }
                Keys.onEnterPressed: (event) => { bar.finder.setSearchScope(scope.modelData.scope); event.accepted = true; }
                Rectangle {
                    visible: scope.activeFocus
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: 7
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent.bg
                }
                Label {
                    id: name
                    anchors.centerIn: parent
                    text: scope.modelData.name
                    font.pixelSize: 12
                    font.letterSpacing: Theme.trackingFor(12)
                    font.weight: 700
                    color: scope.chosen ? Theme.color.label.primary : Finder.listSecondaryInk
                }
                TapHandler {
                    onTapped: bar.finder.setSearchScope(scope.modelData.scope)
                }
            }
        }
    }

    // macOS Finder "Save" Smart Folder pill button at the right end of row 1.
    Rectangle {
        id: saveBtn
        visible: !bar.finder.isPanel
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: Math.round((Finder.scopeRow - height) / 2)
        width: saveLbl.implicitWidth + 20
        height: Finder.scopePill
        radius: 5
        color: saveMa.pressed ? Theme.accent.bg
            : saveMa.containsMouse ? (Finder.dark ? "#464341" : "#dedede")
            : Finder.scopePillFill
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.24)
        activeFocusOnTab: visible
        Accessible.role: Accessible.Button
        Accessible.name: "Save Search"
        Keys.onSpacePressed: (event) => { bar.finder.openSaveSearch(); event.accepted = true; }
        Keys.onReturnPressed: (event) => { bar.finder.openSaveSearch(); event.accepted = true; }
        Keys.onEnterPressed: (event) => { bar.finder.openSaveSearch(); event.accepted = true; }
        Rectangle {
            visible: saveBtn.activeFocus
            anchors.fill: parent
            anchors.margins: -2
            radius: 7
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Label {
            id: saveLbl
            anchors.centerIn: parent
            text: "Save"
            font.pixelSize: 12
            font.weight: 600
            color: saveMa.pressed ? Theme.accent.fg : Theme.color.label.primary
        }
        MouseArea {
            id: saveMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: bar.finder.openSaveSearch()
        }
    }

    Row {
        x: Finder.scopeX
        y: Finder.scopeRow
        height: Finder.scopeRow
        spacing: 8
        PopupButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 74
            items: [{ text: "Kind", value: "kind" }]
            current: "kind"
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "is"
            font.pixelSize: 11
            color: Finder.dark ? Finder.listSecondaryInk : Finder.listPrimaryInk
        }
        PopupButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 125
            items: [
                { text: "Any", value: "any" },
                { text: "Application", value: "application" },
                { text: "Archive", value: "archive" },
                { text: "Document", value: "document" },
                { text: "Folder", value: "folder" },
                { text: "Image", value: "image" },
                { text: "Movie", value: "movie" },
                { text: "Music", value: "music" },
                { text: "PDF", value: "pdf" },
                { text: "Presentation", value: "presentation" },
                { text: "Text", value: "text" },
            ]
            current: bar.finder.searchKind
            onChosen: (value) => bar.finder.setSearchKind(value)
        }
    }
}

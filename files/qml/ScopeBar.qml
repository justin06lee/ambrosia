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
        const s = decodeURIComponent(finder.searchFolder.toString().replace(/\/+$/, ""));
        return s.slice(s.lastIndexOf("/") + 1) || "/";
    }

    height: 2 * Finder.scopeRow

    Rectangle {
        width: bar.width
        height: Finder.scopeRow
        color: Finder.dark ? "#292423" : "#ffffff"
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
        height: 1 / Screen.devicePixelRatio
        color: Finder.scopeRule
    }

    Row {
        x: Finder.scopeLabelX
        height: Finder.scopeRow
        spacing: 6
        Label {
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 4
            text: "Search:"
            font.pixelSize: 12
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
                Label {
                    id: name
                    anchors.centerIn: parent
                    text: scope.modelData.name
                    font.pixelSize: 12
                    font.weight: scope.chosen ? 700 : 600
                    color: scope.chosen ? Theme.color.label.primary : Theme.color.label.secondary
                }
                TapHandler {
                    onTapped: bar.finder.setSearchScope(scope.modelData.scope)
                }
            }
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

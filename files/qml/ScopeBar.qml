import QtQuick
import Ambrosia

// Under the toolbar while searching, Finder's two rows: where to search
// ("Search: This Computer “Folder”", the chosen one on a pill) and the Kind
// criterion ("Kind is Any").
Item {
    id: bar

    required property var finder
    property bool extraSliceOpen: false
    readonly property bool hasFolder: finder.searchFolder.toString().startsWith("file:")
    readonly property string folderName: {
        const raw = finder.searchFolder.toString().replace(/\/+$/, "");
        let s = raw;
        try { s = decodeURIComponent(raw); } catch (e) {}
        return s.slice(s.lastIndexOf("/") + 1) || "/";
    }

    height: (extraSliceOpen ? 3 : 2) * Finder.scopeRow

    SearchScopeSlice {
        id: scopeSlice
        objectName: "finderSearchScopeSlice"
        embedded: true
        dark: Finder.dark
        width: bar.width
        height: Finder.scopeRow
        scopes: [
            { scope: "computer", name: qsTr("This Computer"), shown: true },
            { scope: "folder", name: "“" + bar.folderName + "”", shown: bar.hasFolder },
        ]
        currentScope: bar.finder.searchScope
        showSave: !bar.finder.isPanel
        showAdd: true
        addActive: bar.extraSliceOpen
        onScopeSelectedId: (scope) => bar.finder.setSearchScope(scope)
        onSaveClicked: bar.finder.openSaveSearch()
        onAddCriterionClicked: {
            bar.extraSliceOpen = !bar.extraSliceOpen;
            if (bar.extraSliceOpen) {
                searchForSlice.text = bar.finder.searchTag || "";
                searchForSlice.fieldInput.forceActiveFocus();
            } else if (bar.finder.searchTag !== "") {
                bar.finder.setSearchTag("");
            }
        }
    }

    Rectangle {
        y: Finder.scopeRow
        width: bar.width
        height: Finder.scopeRow
        color: Finder.listHeaderFill
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Finder.scopeX
        y: Finder.scopeRow
        height: Finder.scopeRow
        spacing: 8
        PopupButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 74
            items: [{ text: qsTr("Kind"), value: "kind" }]
            current: "kind"
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("is")
            font.pixelSize: 11
            color: Finder.dark ? Finder.listSecondaryInk : Finder.listPrimaryInk
        }
        PopupButton {
            anchors.verticalCenter: parent.verticalCenter
            width: 125
            items: [
                { text: qsTr("Any"), value: "any" },
                { text: qsTr("Application"), value: "application" },
                { text: qsTr("Archive"), value: "archive" },
                { text: qsTr("Document"), value: "document" },
                { text: qsTr("Folder"), value: "folder" },
                { text: qsTr("Image"), value: "image" },
                { text: qsTr("Movie"), value: "movie" },
                { text: qsTr("Music"), value: "music" },
                { text: qsTr("PDF"), value: "pdf" },
                { text: qsTr("Presentation"), value: "presentation" },
                { text: qsTr("Text"), value: "text" },
            ]
            current: bar.finder.searchKind
            onChosen: (value) => bar.finder.setSearchKind(value)
        }
    }

    // Additional condition row toggled by "+": filters by Finder tag (search:?...&tag=...),
    // combining cleanly with the toolbar query and Kind criterion rather than duplicating toolbar search.
    SearchForSlice {
        id: searchForSlice
        objectName: "finderSearchForSlice"
        visible: bar.extraSliceOpen
        embedded: true
        dark: Finder.dark
        label: qsTr("Tag:")
        suggestions: Tags.all || []
        y: 2 * Finder.scopeRow
        width: bar.width
        height: Finder.scopeRow
        onEdited: (tag) => bar.finder.setSearchTag(tag)
        onAccepted: (tag) => bar.finder.setSearchTag(tag)
        onCancelled: {
            bar.extraSliceOpen = false;
            if (bar.finder.searchTag !== "")
                bar.finder.setSearchTag("");
            bar.finder.focusResults();
        }
    }

    Rectangle {
        y: bar.height - 0.5
        width: bar.width
        height: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
        color: Finder.scopeRule
    }
}

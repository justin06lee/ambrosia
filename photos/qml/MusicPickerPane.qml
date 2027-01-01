import QtQuick
import Ambrosia

// Photos Slideshow Music Library picker pane, pixel-matched to macOS 27.3's
// IPXMusicPickerViewController.nib (239×376 pt) in Dark & Light.
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property bool dark: Theme.dark
    property bool hosted: false
    property var libraries: hosted ? [] : ["Item 1", "Item 2", "Item 3"]
    property int currentLibrary: 0
    property bool menuOpen: false
    property string query: ""
    property string placeholder: qsTr("All")
    property var tracks: []
    property int selectedTrack: -1
    property bool scanning: false
    property bool truncated: false
    property int totalTracks: 0

    signal librarySelected(int index)
    signal queryEdited(string text)
    signal previewToggled()
    signal trackChosen(int index)
    signal trackObjectChosen(var track)

    readonly property var filteredTracks: {
        const q = String(query || "").trim().toLowerCase();
        const src = tracks || [];
        const out = [];
        for (let i = 0; i < src.length; ++i) {
            const item = src[i];
            const title = typeof item === "string" ? item : String((item && item.title) || "");
            if (q === "" || title.toLowerCase().indexOf(q) >= 0)
                out.push({ origIndex: i, raw: item, title: title });
        }
        return out;
    }

    implicitWidth: 239
    implicitHeight: 376
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#262626"
    readonly property color inkPlaceholder: dark ? "#9a9a9a" : "#787878"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 23
        y: 10
        width: 152
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.libraries[root.currentLibrary] || ""
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevCanvas
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 4.5
            width: 12
            height: 15
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.inkPrimary;
                ctx.lineWidth = 1.45;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.8, 6.0);
                ctx.lineTo(6.0, 2.8);
                ctx.lineTo(9.2, 6.0);
                ctx.moveTo(2.8, 9.4);
                ctx.lineTo(6.0, 12.6);
                ctx.lineTo(9.2, 9.4);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint(); }
            }
        }

        MouseArea {
            objectName: "musicPickerLibraryPopup"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.menuOpen = !root.menuOpen
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 183
        y: 10
        width: 34
        height: 24
        radius: 7
        color: root.ctrlFill

        MouseArea {
            objectName: "musicPickerPreviewBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.previewToggled()
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 21
        y: 43
        width: 197
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchCanvas
            anchors.left: parent.left
            anchors.leftMargin: 9
            y: 4.5
            width: 13
            height: 13
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#9a9a9a" : "#787878";
                ctx.lineWidth = 1.25;
                ctx.lineCap = "round";
                ctx.beginPath();
                ctx.arc(5.5, 5.5, 3.8, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(8.3, 8.3);
                ctx.lineTo(11.3, 11.3);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { searchCanvas.requestPaint(); }
            }
        }

        TextInput {
            id: searchInput
            objectName: "musicPickerSearchInput"
            anchors.left: parent.left
            anchors.leftMargin: 25
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 0
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            onTextEdited: {
                if (!root.hosted)
                    root.query = text;
                root.queryEdited(text);
            }
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 25
            anchors.right: parent.right
            anchors.rightMargin: 8
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text.length === 0
            text: root.placeholder
            color: root.inkPlaceholder
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        anchors.left: parent.left
        y: 78
        width: 217
        height: root.height - 78 - ((root.scanning || root.truncated) ? 24 : 0)
        color: root.dark ? "#1e1e1e" : "#ffffff"

        ListView {
            anchors.fill: parent
            clip: true
            model: root.filteredTracks
                ScrollKeeper { scopeKey: root.query }
            delegate: Rectangle {
                required property var modelData
                required property int index
                objectName: "musicPickerTrack_" + index
                width: ListView.view.width
                height: 22
                color: modelData.origIndex === root.selectedTrack
                     ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg)
                     : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.title
                    textFormat: Text.PlainText
                    color: modelData.origIndex === root.selectedTrack ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ "opsz": 12 })
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!root.hosted)
                            root.selectedTrack = modelData.origIndex;
                        root.trackChosen(modelData.origIndex);
                        root.trackObjectChosen(modelData.raw);
                    }
                }
            }
        }
    }

    Text {
        objectName: "musicPickerStatusLabel"
        visible: root.scanning || root.truncated
        anchors.left: parent.left
        anchors.leftMargin: 10
        y: root.height - 20
        width: 197
        elide: Text.ElideRight
        text: root.scanning
            ? "Scanning Music Library\u2026"
            : ("Showing " + (root.tracks ? root.tracks.length : 0) + " of " + root.totalTracks + " tracks")
        textFormat: Text.PlainText
        color: root.inkPlaceholder
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.variableAxes: ({ "opsz": 10 })
        renderType: Text.NativeRendering
    }

    // Library popup menu
    Rectangle {
        visible: root.menuOpen
        anchors.left: parent.left
        anchors.leftMargin: 23
        y: 36; width: 152
        height: libMenuCol.implicitHeight + 8
        radius: 7
        z: 20
        color: root.dark ? "#323030" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#545252" : "#d4d4d4"

        Column {
            id: libMenuCol
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.right: parent.right
            anchors.rightMargin: 4
            y: 4
            Repeater {
                model: root.libraries
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    objectName: "musicPickerLibraryOpt_" + index
                    width: parent.width; height: 22; radius: 5
                    color: libOptMa.containsMouse
                        ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg)
                        : "transparent"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        textFormat: Text.PlainText
                        color: libOptMa.containsMouse ? "#ffffff" : root.inkPrimary
                        font.family: Theme.uiFont; font.pixelSize: 12
                        font.variableAxes: ({ "opsz": 12 }); renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: libOptMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.menuOpen = false;
                            if (!root.hosted)
                                root.currentLibrary = index;
                            root.librarySelected(index);
                        }
                    }
                }
            }
        }
    }
}

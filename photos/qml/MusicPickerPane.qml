import QtQuick
import Ambrosia

// Photos Slideshow Music Library picker pane, pixel-matched to macOS 27.3's
// IPXMusicPickerViewController.nib (239×376 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var libraries: ["Item 1", "Item 2", "Item 3"]
    property int currentLibrary: 0
    property string query: ""
    property string placeholder: "All"
    property var tracks: []
    property int selectedTrack: -1

    signal previewToggled()
    signal trackChosen(int index)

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
        x: 23
        y: 10
        width: 152
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            x: 12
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
            x: parent.width - 20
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
            anchors.fill: parent
            onClicked: root.currentLibrary = (root.currentLibrary + 1) % Math.max(1, root.libraries.length)
        }
    }

    Rectangle {
        x: 183
        y: 10
        width: 34
        height: 24
        radius: 7
        color: root.ctrlFill

        MouseArea {
            anchors.fill: parent
            onClicked: root.previewToggled()
        }
    }

    Rectangle {
        x: 21
        y: 43
        width: 197
        height: 22
        radius: 11
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Canvas {
            id: searchCanvas
            x: 9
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
            x: 25
            y: 0
            width: parent.width - 33
            height: parent.height
            verticalAlignment: TextInput.AlignVCenter
            text: root.query
            onTextEdited: root.query = text
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            selectByMouse: true
        }

        Text {
            x: 25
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
        x: 0
        y: 78
        width: 217
        height: root.height - 78
        color: root.dark ? "#1e1e1e" : "#ffffff"

        ListView {
            anchors.fill: parent
            clip: true
            model: root.tracks
            delegate: Rectangle {
                width: ListView.view.width
                height: 22
                color: index === root.selectedTrack
                     ? (Theme.accentName === "blue" ? "#017aff" : Theme.accent.bg)
                     : "transparent"

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 20
                    elide: Text.ElideRight
                    text: typeof modelData === "string" ? modelData : (modelData.title || "")
                    color: index === root.selectedTrack ? "#ffffff" : root.inkPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ "opsz": 12 })
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedTrack = index;
                        root.trackChosen(index);
                    }
                }
            }
        }
    }
}

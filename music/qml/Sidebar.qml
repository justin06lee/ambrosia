import QtQuick
import Ambrosia
import Music

// macOS 26.6.2 Music floating rounded Liquid Glass sidebar card:
// x=8, y=8, w=199, radius=18, feathered 4-layer drop shadow, #f8f7f7 / #282726,
// active pill #eeeded with Apple Music crimson (#f21a32) icon & label.
Item {
    id: sidebar

    required property Window window
    property string current: "home"
    property string selectedPlaylist: ""
    signal navigate(string section, string playlistId)
    signal newPlaylistRequested()

    width: Look.sidebarWidth + 2 * Look.sidebarInset

    // 4-layer feathered drop shadow matching macOS 26 floating sidebar card
    Repeater {
        model: [
            { dy: 12, pad: 10, a: Look.dark ? 0.24 : 0.05 },
            { dy: 6,  pad: 5,  a: Look.dark ? 0.22 : 0.06 },
            { dy: 2,  pad: 2,  a: Look.dark ? 0.18 : 0.05 },
            { dy: 1,  pad: 0,  a: Look.dark ? 0.14 : 0.04 },
        ]
        Rectangle {
            required property var modelData
            x: card.x - modelData.pad
            y: card.y + modelData.dy - modelData.pad
            width: card.width + 2 * modelData.pad
            height: card.height + 2 * modelData.pad
            radius: Look.sidebarRadius + modelData.pad
            color: Qt.rgba(0, 0, 0, modelData.a)
        }
    }

    Rectangle {
        id: card
        x: Look.sidebarInset
        y: Look.sidebarInset
        width: Look.sidebarWidth
        height: parent.height - 2 * Look.sidebarInset
        radius: Look.sidebarRadius
        color: Look.sidebarFill
        border.width: 0.5
        border.color: Look.sidebarRim
        clip: true

        // Top drag zone + clean matte traffic lights at (11, 11) inside card = (19, 19) in window
        Item {
            id: topZone
            width: parent.width
            height: 44
            DragHandler { onActiveChanged: if (active) sidebar.window.startSystemMove() }
            TrafficLights {
                x: 11
                y: 11
                window: sidebar.window
            }
        }

        component NavRow: Rectangle {
            id: nav
            property string key: ""
            property string playlistId: ""
            property string iconName: ""
            property string label: ""
            readonly property bool selected: sidebar.current === key && (playlistId === "" || sidebar.selectedPlaylist === playlistId)

            x: 10
            width: card.width - 20
            height: 32
            radius: 10
            color: selected ? Look.selectedRow : (rowMouse.containsMouse ? Look.hoverRow : "transparent")

            Row {
                anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                spacing: 9

                Glyph {
                    name: nav.iconName
                    width: 17
                    height: 17
                    color: nav.selected ? Look.accent : Look.ink
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: nav.label
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: nav.selected ? Font.Medium : Font.Normal
                    color: nav.selected ? Look.accent : Look.ink
                    elide: Text.ElideRight
                    width: parent.width - 28
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }

            MouseArea {
                id: rowMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: sidebar.navigate(nav.key, nav.playlistId)
            }
        }

        component SectionHead: Text {
            x: 18
            topPadding: 14
            bottomPadding: 4
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Look.tertiary
            renderType: Text.NativeRendering
        }

        Flickable {
            anchors { top: topZone.bottom; left: parent.left; right: parent.right; bottom: userFooter.top }
            contentHeight: navCol.implicitHeight + 12
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: navCol
                width: parent.width
                spacing: 1

                NavRow { key: "search"; iconName: "search"; label: "Search" }
                NavRow { key: "home"; iconName: "home"; label: "Home" }
                NavRow { key: "applemusic"; iconName: "songs"; label: "Apple Music" }
                NavRow { key: "radio"; iconName: "albums"; label: "Radio" }

                SectionHead { text: "Library" }
                NavRow { key: "recent"; iconName: "clock"; label: "Recently Added" }
                NavRow { key: "artists"; iconName: "artist"; label: "Artists" }
                NavRow { key: "albums"; iconName: "albums"; label: "Albums" }
                NavRow { key: "songs"; iconName: "songs"; label: "Songs" }

                SectionHead { text: "Playlists" }
                NavRow { key: "playlists"; iconName: "playlists"; label: "All Playlists" }

                Repeater {
                    model: Library.playlists
                    NavRow {
                        required property var modelData
                        key: "playlist"
                        playlistId: modelData.id
                        iconName: "playlists"
                        label: modelData.name
                    }
                }

                // + New Playlist button
                Rectangle {
                    x: 10
                    width: card.width - 20
                    height: 30
                    radius: 10
                    color: addMouse.containsMouse ? Look.hoverRow : "transparent"
                    Row {
                        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                        spacing: 9
                        Glyph { name: "plus"; width: 15; height: 15; color: Look.secondary; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: "New Playlist"
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Look.secondary
                            renderType: Text.NativeRendering
                        }
                    }
                    MouseArea {
                        id: addMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: sidebar.newPlaylistRequested()
                    }
                }
            }
        }

        // User profile avatar pill at bottom-left, matching macOS 26.6.2 Music sidebar
        Item {
            id: userFooter
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 46

            Row {
                anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 9

                Rectangle {
                    width: 26
                    height: 26
                    radius: 13
                    color: Look.dark ? "#556478" : "#89a3bd"
                    Text {
                        anchors.centerIn: parent
                        text: App.userInitials
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
                Text {
                    text: App.userName
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: Look.ink
                    anchors.verticalCenter: parent.verticalCenter
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}

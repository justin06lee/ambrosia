import QtQuick
import QtQuick.Window
import Ambrosia
import Files

// Get Info (⌘I): one item's window. Its name, size and date at the top,
// then Finder's sections, each opened and closed by its title: General,
// More Info, Name & Extension (renames, undoably), Comments, Open with,
// Preview and Sharing & Permissions. The window is as tall as what's open.
// Placed on Finder's measurements, in points.
Window {
    id: win

    required property url startUrl
    readonly property url url: info.url
    readonly property bool looksActive: active
    readonly property Appearance appearance: Appearance {}
    readonly property int titleBar: 31

    width: Finder.infoWidth
    height: Math.min(titleBar + sections.height, Screen.desktopAvailableHeight - 40)
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: info.name + " Info"

    ItemInfo {
        id: info
        Component.onCompleted: url = win.startUrl
        // The fields show the item as it is now (another window renamed it,
        // an undo did), unless they're being edited.
        onChanged: {
            if (!nameInput.activeFocus)
                nameInput.text = name;
            if (!comments.activeFocus)
                comments.text = comment;
        }
    }

    // Name & Extension: a new name renames the item, as Finder's field does.
    property int renaming: -1
    function rename(name) {
        if (name === "" || name === info.name || renaming >= 0) {
            nameInput.text = info.name;
            return;
        }
        renaming = FileOps.rename(info.url, name);
    }
    Connections {
        target: FileOps
        function onFinished(id, urls, ok) {
            if (id !== win.renaming)
                return;
            win.renaming = -1;
            if (ok && urls.length > 0)
                info.url = urls[0];
            nameInput.text = info.name;
        }
    }
    // Closing the window keeps an edit in progress, as leaving its field does.
    onClosing: {
        if (comments.activeFocus && comments.text !== info.comment)
            info.comment = comments.text;
        if (nameInput.activeFocus && nameInput.text !== info.name)
            rename(nameInput.text);
    }

    Shortcut {
        sequences: ["Ctrl+W", "Meta+W"]
        onActivated: win.close()
    }

    onVisibleChanged: if (visible) App.decorate(win, Finder.infoRadius)
    Component.onCompleted: if (visible) App.decorate(win, Finder.infoRadius)

    // A row of General: its label right-aligned (SemiBold), its value after it (Medium).
    component Field: Item {
        id: field
        property string label
        property string value
        property bool wrap: false
        width: parent ? parent.width : 0
        height: Math.max(15, valLbl.implicitHeight + 1)
        Label {
            x: 68.5 - width
            y: 1
            font.pixelSize: 11
            font.weight: 600
            text: field.label
        }
        Label {
            id: valLbl
            x: 73
            y: 1
            width: field.width - x - 10
            font.pixelSize: 11
            font.weight: 500
            text: field.value
            wrapMode: field.wrap ? Text.Wrap : Text.NoWrap
            maximumLineCount: field.wrap ? 2 : 1
            elide: Text.ElideMiddle
        }
    }

    // A box a field is edited in.
    component Box: Rectangle {
        property bool focused: false
        x: 12
        width: (parent ? parent.width : 0) - 24
        radius: 5
        color: Theme.dark ? "#191818" : "#ffffff"
        border.width: 1
        border.color: focused ? "transparent" : Finder.infoRule
        Rectangle {
            visible: parent.focused
            anchors.fill: parent
            anchors.margins: -2.5
            radius: parent.radius + 2.5
            color: "transparent"
            border.width: 2.5
            border.color: Theme.dark ? "#2f6490" : "#90aef5"
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: Finder.infoRadius
        color: Finder.infoPage
        border.width: 1
        border.color: Theme.dark ? "#43403e" : "#14000000"

        // The title bar: elevated macOS 26 Dark bar (#2c2a28) / white Light bar,
        // traffic lights, item icon, and bold title.
        Rectangle {
            width: parent.width - 1
            x: 0.5
            y: 0.5
            height: win.titleBar - 0.5
            topLeftRadius: Finder.infoRadius - 0.5
            topRightRadius: Finder.infoRadius - 0.5
            color: Finder.infoTitleBar
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TrafficLights {
                x: 8
                y: 8
                window: win
            }
            Row {
                x: 76
                width: parent.width - x - 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                FileIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 16
                    kind: info.isDir ? "folder" : "document"
                    tint: info.tint
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 20
                    elide: Text.ElideMiddle
                    font.pixelSize: 13
                    font.weight: 700
                    text: win.title
                    color: win.active ? (Theme.dark ? "#9e9d9d" : "#454545") : Theme.color.label.secondary
                }
            }
            Rectangle {
                y: parent.height - 0.5
                width: parent.width
                height: 0.5
                color: Finder.infoRule
            }
        }

        Flickable {
            y: win.titleBar
            width: parent.width
            height: parent.height - y
            contentHeight: sections.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: sections
                width: parent.width

                // Its icon, name and size, when it last changed, and its tags.
                Item {
                    width: parent.width
                    height: 120 - win.titleBar
                    Thumbnail {
                        x: 10
                        y: 38 - win.titleBar
                        width: 32
                        height: 32
                        url: info.fileUrl
                        source: info.thumb
                        isDir: info.isDir
                        badge: info.badge
                        tint: info.tint
                    }
                    Label {
                        x: 48
                        y: 54 - win.titleBar - baselineOffset
                        width: sizeLabel.x - x - 8
                        font.pixelSize: 13
                        font.weight: 700
                        text: info.name
                        elide: Text.ElideMiddle
                    }
                    Label {
                        id: sizeLabel
                        x: parent.width - 9 - width
                        y: 54 - win.titleBar - baselineOffset
                        font.pixelSize: 13
                        font.weight: 700
                        text: info.size
                    }
                    Label {
                        x: 48
                        y: 70 - win.titleBar - baselineOffset
                        width: parent.width - x - 9
                        font.pixelSize: 11
                        text: "Modified: " + info.modified
                        color: Theme.color.label.secondary
                        elide: Text.ElideRight
                    }
                    // Its tags, a token each, then a field for another (top-aligned placeholder like macOS 26).
                    TagField {
                        x: 2
                        y: 82 - win.titleBar
                        width: parent.width - 4
                        height: 36
                        textTop: 4
                        placeholderSize: 12
                        item: info
                    }
                }

                InfoSection {
                    title: "General:"
                    width: parent.width
                    Repeater {
                        model: [["Kind:", info.kind], ["Size:", info.sizeDetail], ["Where:", info.where],
                                ["Created:", info.created], ["Modified:", info.modified]].filter(row => row[1] !== "")
                        Field {
                            required property var modelData
                            label: modelData[0]
                            value: modelData[1]
                            wrap: modelData[0] === "Where:"
                        }
                    }
                }

                InfoSection {
                    title: "More Info:"
                    open: false
                    width: parent.width
                    Label {
                        x: 12
                        height: 14
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                        text: "Last opened: " + info.opened
                    }
                }

                InfoSection {
                    title: "Name & Extension:"
                    open: false
                    width: parent.width
                    Box {
                        height: 22
                        focused: nameInput.activeFocus
                        TextInput {
                            id: nameInput
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            readOnly: !info.url.toString().startsWith("file:")
                            text: info.name
                            font.family: Theme.uiFont
                            font.pixelSize: 13
                            color: Theme.color.label.primary
                            selectionColor: Theme.accent.bg
                            selectedTextColor: Theme.accent.fg
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            onEditingFinished: win.rename(text)
                            Keys.onEscapePressed: {
                                text = info.name;
                                focus = false;
                            }
                        }
                    }
                }

                InfoSection {
                    title: "Comments:"
                    open: false
                    width: parent.width
                    Box {
                        height: 52
                        focused: comments.activeFocus
                        TextEdit {
                            id: comments
                            anchors.fill: parent
                            anchors.margins: 5
                            clip: true
                            text: info.comment
                            wrapMode: TextEdit.Wrap
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            color: Theme.color.label.primary
                            selectionColor: Theme.accent.bg
                            selectedTextColor: Theme.accent.fg
                            selectByMouse: true
                            renderType: Text.NativeRendering
                            onActiveFocusChanged: if (!activeFocus && text !== info.comment) info.comment = text
                        }
                    }
                }

                InfoSection {
                    visible: !info.isDir && info.appName !== ""
                    title: "Open with:"
                    open: false
                    width: parent.width
                    Row {
                        x: 12
                        height: 18
                        spacing: 5
                        Image {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            source: info.appIcon !== "" ? "image://icon/" + info.appIcon : ""
                            sourceSize: Qt.size(32, 32)
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            font.pixelSize: 11
                            text: info.appName + " (default)"
                        }
                    }
                }

                InfoSection {
                    title: "Preview:"
                    width: parent.width
                    Item {
                        width: parent.width
                        height: info.preview === "image" ? picture.height : info.preview === "text" ? 480 : 128
                        Image {
                            id: picture
                            visible: info.preview === "image"
                            x: 16.5
                            width: parent.width - 33
                            height: info.pictureSize.width > 0 ? Math.min(480, Math.round(width * info.pictureSize.height / info.pictureSize.width)) : 0
                            source: visible ? (info.thumb !== "" ? info.thumb : info.fileUrl) : ""
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                            smooth: true
                            mipmap: true
                        }
                        // Text, on a page of a letter's shape.
                        Rectangle {
                            visible: info.preview === "text"
                            x: 16.5
                            width: parent.width - 33
                            height: parent.height
                            radius: 6
                            color: Finder.infoPage
                            border.width: Theme.dark ? 0 : 1
                            border.color: Finder.infoRule
                            clip: true
                            Text {
                                x: 8
                                width: parent.width - 16
                                topPadding: 8
                                text: visible ? info.text.slice(0, 8000) : ""
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.family: "monospace"
                                font.pixelSize: 11
                                lineHeightMode: Text.FixedHeight
                                lineHeight: 14
                                color: Theme.color.label.primary
                                renderType: Text.NativeRendering
                            }
                        }
                        FileIcon {
                            visible: info.preview === "generic"
                            anchors.horizontalCenter: parent.horizontalCenter
                            size: 128
                            kind: info.isDir ? "folder" : "document"
                            badge: info.badge
                            tint: info.tint
                        }
                    }
                }

                InfoSection {
                    title: "Sharing & Permissions:"
                    open: false
                    width: parent.width
                    Label {
                        x: 12
                        height: 18
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: 11
                        text: info.access + ":"
                    }
                    Box {
                        height: 18 * (1 + info.permissions.length) + 2
                        color: "transparent"
                        Column {
                            x: 1
                            y: 1
                            width: parent.width - 2
                            Repeater {
                                model: [{ name: "Name", privilege: "Privilege", head: true }].concat(info.permissions)
                                Rectangle {
                                    required property var modelData
                                    required property int index
                                    width: parent.width
                                    height: 18
                                    color: index % 2 === 0 ? "transparent" : Finder.stripe
                                    Label {
                                        x: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.pixelSize: 11
                                        text: parent.modelData.name
                                        color: parent.modelData.head ? Theme.color.label.secondary : Theme.color.label.primary
                                    }
                                    Label {
                                        x: Math.round(parent.width * 0.58)
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.pixelSize: 11
                                        text: parent.modelData.privilege
                                        color: parent.modelData.head ? Theme.color.label.secondary : Theme.color.label.primary
                                    }
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 4 }
                }
            }
        }
    }
}

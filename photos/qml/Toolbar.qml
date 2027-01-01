import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import Photos
import "photos.mjs" as Logic

// The bar, 52 tall and over the pictures: the lights; the sidebar's button
// (it moves with the sidebar's edge, as a Mac's); Back, while a picture is
// open; the slider that sets how large the pictures are (a grid's, or the
// open picture's zoom); in the middle the library's three views, the
// chosen on a pill that slides, or the open picture's day and time; at the
// right Info, Favorite and Rotate on one capsule, and Search, a circle
// that opens into a field. The window moves by what is left of it.
Item {
    id: toolbar

    required property var window
    required property var viewer
    readonly property bool front: window.looksActive
    readonly property real out: window.sidebarOut
    // Search is a field while it is being typed in or holds words.
    property bool searchOpen: false
    // Back is there while a picture is open: it comes and goes.
    property real backOut: window.viewing ? 1 : 0
    Behavior on backOut { NumberAnimation { duration: Theme.reduceMotion ? 0 : 180; easing.type: Easing.OutCubic } }

    height: Look.toolbar

    function focusSearch() {
        searchOpen = true;
        field.forceActiveFocus();
        field.selectAll();
    }
    function closeSearch() {
        field.text = "";
        window.query = "";
        searchOpen = false;
        window.takeKeys();
    }

    Item {
        width: parent.width
        height: Look.toolbar
        DragHandler {
            target: null
            onActiveChanged: if (active) toolbar.window.startSystemMove()
        }
        TapHandler { onDoubleTapped: App.titleBarDoubleClick(toolbar.window) }
    }

    TrafficLights {
        anchors.left: parent.left
        anchors.leftMargin: Look.lightsX
        y: Look.lightsY
        window: toolbar.window
    }

    // The sidebar's button: lit while the sidebar is out.
    Capsule {
        id: listButton
        readonly property real logicalX: Look.listButtonX + (Look.sidebarWidth - Look.listButtonEnd - Look.circle - Look.listButtonX) * toolbar.out
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.circleY
        width: Look.circle
        height: Look.circle
        Accessible.role: Accessible.Button
        Accessible.name: toolbar.window.sidebarShown ? qsTr("Hide Sidebar") : qsTr("Show Sidebar")
        Item {
            width: Look.circle
            height: Look.circle
            ToolButton {
                x: 0
                y: 0
                window: toolbar.window
                glyph: "sidebar"
                glyphSize: 20
                onClicked: toolbar.window.toggleSidebar()
            }
        }
    }
    // Back to the grid.
    Capsule {
        id: back
        readonly property real logicalX: listButton.logicalX + Look.circle + Look.barGap + Look.listButtonEnd * toolbar.out
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.circleY
        width: Look.circle
        height: Look.circle
        visible: toolbar.backOut > 0
        opacity: toolbar.backOut
        scale: 0.8 + 0.2 * toolbar.backOut
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Back")
        Item {
            width: Look.circle
            height: Look.circle
            ToolButton {
                x: 0
                y: 0
                window: toolbar.window
                glyph: "chevronLeft"
                glyphSize: 18
                onClicked: toolbar.window.closeViewer()
            }
        }
    }

    // How large: a small picture, the slider, a large one.
    Capsule {
        id: sizer
        readonly property bool usable: !toolbar.window.cards
        readonly property real place: toolbar.window.viewing ? toolbar.viewer.place : toolbar.window.zoom / (Logic.zooms.length - 1)
        readonly property real trackX: (width - Look.sliderTrack) / 2
        readonly property real logicalX: back.logicalX + (Look.circle + Look.barGap) * toolbar.backOut
        function set(place) {
            const at = Math.max(0, Math.min(1, place));
            if (toolbar.window.viewing)
                toolbar.viewer.setPlace(at);
            else
                toolbar.window.zoom = Math.round(at * (Logic.zooms.length - 1));
        }
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.controlY
        width: Look.slider
        activeFocusOnTab: sizer.usable
        Accessible.role: Accessible.Slider
        Accessible.name: qsTr("Zoom")
        Keys.onLeftPressed: (event) => { if (sizer.usable) { toolbar.window.zoomOut(); event.accepted = true; } }
        Keys.onRightPressed: (event) => { if (sizer.usable) { toolbar.window.zoomIn(); event.accepted = true; } }
        Keys.onPressed: (event) => {
            if (!sizer.usable) return;
            if (event.key === Qt.Key_Minus) { toolbar.window.zoomOut(); event.accepted = true; }
            else if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal) { toolbar.window.zoomIn(); event.accepted = true; }
            else if (event.key === Qt.Key_Home) { sizer.set(0); event.accepted = true; }
            else if (event.key === Qt.Key_End) { sizer.set(1); event.accepted = true; }
        }
        Item {
            // Zoom slider (-..+) stays physically LTR so small/large icons & track never collide in RTL.
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            width: sizer.width
            height: Look.control
            Glyph {
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                name: "small"
                size: 16
                color: !sizer.usable ? Look.glyphOff : toolbar.front ? Look.glyph : Look.glyphInactive
                MouseArea { anchors.fill: parent; anchors.margins: -6; enabled: sizer.usable; onClicked: toolbar.window.zoomOut() }
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                name: "large"
                size: 16
                color: !sizer.usable ? Look.glyphOff : toolbar.front ? Look.glyph : Look.glyphInactive
                MouseArea { anchors.fill: parent; anchors.margins: -6; enabled: sizer.usable; onClicked: toolbar.window.zoomIn() }
            }
            Rectangle {
                x: sizer.trackX
                anchors.verticalCenter: parent.verticalCenter
                width: Look.sliderTrack
                height: 4
                radius: 2
                color: Look.track
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
                border.color: Look.dark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.24)
                opacity: sizer.usable ? 1 : 0.5
                Rectangle {
                    width: Math.max(0, knob.x - sizer.trackX + Look.sliderKnob / 2)
                    height: parent.height
                    radius: 2
                    color: toolbar.front ? Look.trackFilledActive : Look.trackFilled
                }
            }
            Rectangle {
                id: knob
                x: sizer.trackX + sizer.place * (Look.sliderTrack - Look.sliderKnob)
                anchors.verticalCenter: parent.verticalCenter
                width: Look.sliderKnob
                height: Look.sliderKnobHeight
                radius: height / 2
                color: Look.knob
                border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : (Look.dark ? 0 : 0.5)
                border.color: (Theme.increaseContrast || Theme.showBorders)
                    ? (Look.dark ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(0, 0, 0, 0.35))
                    : "#30000000"
                opacity: !sizer.usable ? 0.4 : toolbar.front ? 1 : 0.6
                // (A step of a grid's slides; a drag is followed as it goes.)
                Behavior on x { enabled: !slide.pressed && !Theme.reduceMotion; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            }
            Rectangle {
                visible: sizer.activeFocus
                x: knob.x - 2
                y: knob.y - 2
                width: knob.width + 4
                height: knob.height + 4
                radius: height / 2
                color: "transparent"
                border.width: 2
                border.color: Theme.accent.bg
            }
            WheelHandler {
                enabled: sizer.usable
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: (wheel) => {
                    if (wheel.angleDelta.y > 0) toolbar.window.zoomIn();
                    else if (wheel.angleDelta.y < 0) toolbar.window.zoomOut();
                    wheel.accepted = true;
                }
            }
            MouseArea {
                id: slide
                x: sizer.trackX - 4
                width: Look.sliderTrack + 8
                height: parent.height
                enabled: sizer.usable
                preventStealing: true
                function at(mouseX) {
                    return (mouseX - 4 - Look.sliderKnob / 2) / (Look.sliderTrack - Look.sliderKnob);
                }
                onPressed: (mouse) => sizer.set(at(mouse.x))
                onPositionChanged: (mouse) => { if (pressed) sizer.set(at(mouse.x)); }
                onReleased: toolbar.window.takeKeys()
            }
        }
    }

    // The library's views.
    Capsule {
        id: switcher
        readonly property var views: [{ key: "years", name: qsTr("Years") }, { key: "months", name: qsTr("Months") }, { key: "all", name: qsTr("All Photos") }]
        readonly property int at: Math.max(0, views.findIndex(each => each.key === toolbar.window.view))
        readonly property real logicalX: Math.max(sizer.logicalX + sizer.width + 12, Math.round((toolbar.width - width) / 2))
        readonly property real actionsLogicalX: toolbar.width - Look.searchEnd - finder.width - Look.barGap - actions.width
        // (Not while a search is on, nor where the field or actions would lie over it.)
        readonly property bool shown: toolbar.window.source === "library" && !toolbar.window.viewing && !toolbar.window.searching
            && (logicalX + width + 8 <= actionsLogicalX)
            && (!toolbar.searchOpen || toolbar.width - (logicalX + width) >= Look.searchEnd + Look.searchWidth + Look.barGap + actions.width + 12)
        anchors.left: parent.left
        anchors.leftMargin: logicalX
        y: Look.circleY
        width: 3 * Look.segment
        height: Look.circle
        visible: opacity > 0
        opacity: shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160 } }
        Accessible.role: Accessible.PageTabList
        Accessible.name: qsTr("View")
        Item {
            width: switcher.width
            height: switcher.height
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 2 + switcher.at * Look.segment
                y: 2
                width: Look.segment - 4
                height: parent.height - 4
                radius: height / 2
                color: Look.pill
                Behavior on anchors.leftMargin { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200; easing.type: Easing.OutCubic } }
            }
            Repeater {
                model: switcher.views
                Item {
                    id: part
                    required property var modelData
                    required property int index
                    readonly property bool chosen: switcher.at === index
                    anchors.left: parent.left
                    anchors.leftMargin: index * Look.segment
                    width: Look.segment
                    height: switcher.height
                    activeFocusOnTab: switcher.shown
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.name
                    Accessible.selected: chosen
                    Keys.onSpacePressed: (event) => { if (switcher.shown) { toolbar.window.show(part.modelData.key); event.accepted = true; } }
                    Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (switcher.shown) { toolbar.window.show(part.modelData.key); event.accepted = true; } }
                    Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (switcher.shown) { toolbar.window.show(part.modelData.key); event.accepted = true; } }
                    Keys.onLeftPressed: (event) => {
                        if (!switcher.shown) return;
                        const prev = (switcher.at - 1 + switcher.views.length) % switcher.views.length;
                        toolbar.window.show(switcher.views[prev].key);
                        event.accepted = true;
                    }
                    Keys.onRightPressed: (event) => {
                        if (!switcher.shown) return;
                        const next = (switcher.at + 1) % switcher.views.length;
                        toolbar.window.show(switcher.views[next].key);
                        event.accepted = true;
                    }
                    Rectangle {
                        visible: part.activeFocus
                        x: 2; y: 2; width: part.width - 4; height: part.height - 4
                        radius: height / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent.bg
                    }
                    Label {
                        anchors.centerIn: parent
                        text: qsTr(part.modelData.name)
                        font.weight: part.chosen ? 600 : 500
                        color: toolbar.front ? (part.chosen ? Look.glyph : Look.segmentInk) : (part.chosen ? Look.segmentChosenInactive : Look.segmentInkInactive)
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: switcher.shown
                        onClicked: toolbar.window.show(part.modelData.key)
                    }
                }
            }
        }
    }
    // The open picture's day, and its time under it.
    Column {
        readonly property var photo: toolbar.viewer.photo
        readonly property real leftBound: sizer.logicalX + sizer.width + 12
        readonly property real rightBound: toolbar.width - Look.searchEnd - finder.width - Look.barGap - actions.width - 12
        readonly property real room: Math.max(0, rightBound - leftBound)
        anchors.left: parent.left
        anchors.leftMargin: leftBound + Math.max(0, (room - width) / 2)
        y: 10
        width: Math.min(room, Math.max(day.implicitWidth, time.implicitWidth))
        visible: opacity > 0 && room >= 48
        opacity: toolbar.window.viewing && photo.stamp !== undefined ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160 } }
        Label {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, parent.width)
            elide: Text.ElideRight
            text: parent.photo.stamp !== undefined ? Logic.localeDayTitle(parent.photo.stamp) : ""
            font.weight: 700
            color: toolbar.front ? Look.title : Look.textInactive
        }
        Label {
            id: time
            anchors.horizontalCenter: parent.horizontalCenter
            text: parent.photo.stamp !== undefined ? Logic.localeTimeText(parent.photo.stamp, App.hour24) : ""
            font.pixelSize: 11
            color: toolbar.front ? Look.second : Look.faint
        }
    }

    // What is done to the chosen pictures, or to the one open.
    Capsule {
        id: actions
        readonly property bool some: toolbar.window.targetCount > 0
        anchors.right: finder.left
        anchors.rightMargin: Look.barGap
        y: Look.controlY
        width: 3 * Look.control
        ToolButton {
            window: toolbar.window
            glyph: "info"
            usable: actions.some
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Info")
            onClicked: toolbar.window.showInfo()
        }
        ToolButton {
            window: toolbar.window
            glyph: toolbar.window.targetFavorite ? "heartFill" : "heart"
            usable: actions.some
            Accessible.role: Accessible.Button
            Accessible.name: toolbar.window.targetFavorite ? qsTr("Unfavorite") : qsTr("Favorite")
            onClicked: toolbar.window.toggleFavorite()
        }
        ToolButton {
            window: toolbar.window
            glyph: "rotate"
            usable: actions.some
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Rotate")
            onClicked: toolbar.window.rotate(true)
        }
    }

    // Search: a circle; a field while it is used.
    Capsule {
        id: finder
        readonly property bool wide: toolbar.searchOpen
        anchors.right: parent.right
        anchors.rightMargin: Look.searchEnd
        y: Look.circleY
        width: wide ? Look.searchWidth : Look.circle
        height: Look.circle
        Behavior on width { NumberAnimation { duration: Theme.reduceMotion ? 0 : 200; easing.type: Easing.OutCubic } }
        Item {
            width: finder.width
            height: finder.height
            clip: true
            Glyph {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 16
                color: toolbar.front ? (finder.wide ? Look.second : Look.glyph) : Look.glyphInactive
            }
            MouseArea {
                anchors.fill: parent
                enabled: !finder.wide
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Search")
                onClicked: toolbar.focusSearch()
            }
            TextInput {
                id: field
                visible: finder.wide
                anchors.left: parent.left
                anchors.leftMargin: 35
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: TextInput.AlignLeft
                clip: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: Look.text
                selectionColor: Look.selection
                selectedTextColor: Look.text
                selectByMouse: true
                renderType: Text.NativeRendering
                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Search")
                Timer {
                    id: photosSearchDebounce
                    interval: 80
                    onTriggered: toolbar.window.query = field.text
                }
                onTextEdited: {
                    if (text === "") {
                        photosSearchDebounce.stop();
                        toolbar.window.query = "";
                    } else {
                        photosSearchDebounce.restart();
                    }
                }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } photosSearchDebounce.stop(); toolbar.closeSearch(); }
                Keys.onPressed: (event) => {
                    if ((event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) && event.key === Qt.Key_Period) {
                        photosSearchDebounce.stop();
                        toolbar.closeSearch();
                        event.accepted = true;
                    }
                }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                    if (photosSearchDebounce.running) { photosSearchDebounce.stop(); toolbar.window.query = field.text; }
                    toolbar.window.takeKeys();
                }
                Keys.onDownPressed: {
                    if (photosSearchDebounce.running) { photosSearchDebounce.stop(); toolbar.window.query = field.text; }
                    toolbar.window.takeKeys();
                }
                // Left with nothing in it, it is a circle again.
                onActiveFocusChanged: {
                    if (!activeFocus && text === "" && toolbar.window.active)
                        toolbar.searchOpen = false;
                }
                Label {
                    visible: field.text === ""
                    anchors.left: parent.left
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Search")
                    color: toolbar.front ? Look.second : Look.glyphInactive
                }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; searchCtxMenu.open(); }
                }
                Platform.Menu {
                    id: searchCtxMenu
                    onAboutToShow: toolbar.window.menusOpen++
                    onAboutToHide: toolbar.window.menusOpen = Math.max(0, toolbar.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Cut"); enabled: field.selectedText.length > 0; onTriggered: { field.cut(); toolbar.window.query = field.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: field.selectedText.length > 0; onTriggered: field.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: field.canPaste; onTriggered: { field.paste(); toolbar.window.query = field.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: field.text.length > 0; onTriggered: field.selectAll() }
                    Platform.MenuItem { text: qsTr("Clear"); enabled: field.text.length > 0; onTriggered: { field.text = ""; toolbar.window.query = ""; } }
                }
            }
            Glyph {
                anchors.right: parent.right
                anchors.rightMargin: 11
                anchors.verticalCenter: parent.verticalCenter
                visible: finder.wide && field.text !== ""
                name: "clear"
                size: 16
                color: Look.second
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: {
                        field.text = "";
                        toolbar.window.query = "";
                        field.forceActiveFocus();
                    }
                }
            }
        }
    }
}

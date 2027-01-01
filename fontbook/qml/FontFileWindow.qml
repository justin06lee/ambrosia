import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Window
import Ambrosia
import FontBook
import "fontbook.mjs" as Book

// A font file that isn't on the computer, opened: 500 by 432 as macOS 27's
// (Look.qml), its name on a bar 32 tall, a pop-up of its styles and one
// of what to show (its alphabet or every character), the sample, and
// Install, which copies the file into the user's fonts.
Window {
    id: win

    // The file's address, and what the Library read of it (inspect).
    property string file
    property var told: ({ styles: [], family: "", loaded: "", installed: false })
    property int styleAt: 0
    property string showing: "sample"
    property bool alreadyInstalled: Boolean(told.installed)
    property bool validationReady: alreadyInstalled
    property bool validationExpanded: false
    property bool canReplace: false
    readonly property var style: told.styles[styleAt] ?? null
    signal installed(string family)

    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property int corner: Look.previewRadius
    readonly property color ink: looksActive ? Look.text : Look.textInactive
    onActiveChanged: if (active) menusOpen = 0

    function takeKeys() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {
        visibility = visibility === Window.Maximized ? Window.Windowed : Window.Maximized;
    }
    function install() {
        const done = Library.install([win.file], Prefs.installLocation);
        if (done.installed.length > 0) {
            win.installed(done.installed[0]);
            win.close();
        } else {
            failed.visible = true;
        }
    }

    width: Look.previewWidth
    height: Look.previewHeight
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    visible: true
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: told.family

    readonly property Appearance appearance: Appearance {}
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.previewRadius);
            Qt.callLater(App.shown, win, true);
        }
    }
    Component.onCompleted: takeKeys()

    Shortcut { sequences: ["Ctrl+W", "Meta+W", "Ctrl+.", "Meta+."]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.showMinimized() }

    Repertoire {
        id: repertoire
        file: win.showing === "repertoire" ? (win.style?.file ?? "") : ""
        index: win.style?.index ?? 0
    }

    Rectangle {
        LayoutMirroring.enabled: Theme.isRtl
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        radius: win.corner
        color: Look.previewGround
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
        border.color: Look.dark ? "#9a9a9a" : "#444444"

        Item {
            id: keys
            focus: true
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.install(); }
            Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.install(); }
            Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } win.close(); }
        }

        // The title bar: the window moves by it.
        Rectangle {
            width: parent.width
            height: Look.titleBar
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.previewTitleFill
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler { onDoubleTapped: App.titleBarDoubleClick(win) }
            TrafficLights {
                anchors.left: parent.left
                anchors.leftMargin: 9
                y: 9
                window: win
                zoomable: true
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 84
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: win.told.family
                weight: 700
                color: win.looksActive ? (Look.dark ? "#a4a3a2" : "#565656") : Look.titleInactive
            }
        }
        Rectangle { y: Look.titleBar; width: parent.width; height: 0.5; color: Look.previewTitleRule }

        PrefPopup {
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 48
            width: 230
            below: true
            enabled: win.told.styles.length > 1
            color: enabled ? Look.popUp : Look.popUpOff
            items: win.told.styles.map((style, index) => ({ text: style.name, value: index }))
            current: win.styleAt
            onChosen: (value) => win.styleAt = value
        }
        PrefPopup {
            anchors.left: parent.left
            anchors.leftMargin: 254
            y: 48
            width: 230
            color: Look.popUp
            items: [{ text: qsTr("Default Sample"), value: "sample" }, { text: qsTr("Repertoire"), value: "repertoire" }]
            current: win.showing
            onChosen: (value) => win.showing = value
        }

        Item {
            y: 84
            width: parent.width
            height: parent.height - y - footerBar.height - (validationBar.visible ? validationBar.height : 0) - 1
            clip: true

            // As large as fits: a font with tall lines is drawn smaller.
            Text {
                visible: win.showing === "sample"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                y: 3.0
                height: parent.height - 10
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.WrapAnywhere
                fontSizeMode: Text.Fit
                minimumPixelSize: 12
                text: win.told.styles.length > 0 ? Book.specimen(win.told) : ""
                textFormat: Text.PlainText
                font.family: win.told.loaded
                font.styleName: win.style?.name ?? ""
                font.pixelSize: 36
                font.letterSpacing: -0.28
                font.hintingPreference: Font.PreferNoHinting
                lineHeight: 0.98
                renderType: Text.NativeRendering
                color: win.looksActive ? (Look.dark ? "#e2e1e1" : "#2c2c2c") : Look.textInactive
            }
            GridView {
                visible: win.showing === "repertoire"
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 20
                height: parent.height
                topMargin: 8
                bottomMargin: 8
                cellWidth: 46
                cellHeight: 46
                model: repertoire
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: ScrollThumb {}
                delegate: Item {
                    id: cell
                    required property string glyph
                    width: 46
                    height: 46
                    Rectangle {
                        width: 38
                        height: 38
                        radius: 6
                        color: Look.cardFill
                        border.width: 1
                        border.color: Look.cardRim
                        Text {
                            anchors.centerIn: parent
                            text: cell.glyph
                            font.family: win.told.loaded
                            font.styleName: win.style?.name ?? ""
                            font.pixelSize: 19
                            color: win.ink
                        }
                    }
                }
            }
        }

        // Validation Report disclosure row when a version of this font is already installed.
        Rectangle {
            id: validationBar
            visible: win.alreadyInstalled && win.validationReady
            y: footerBar.y - height
            width: parent.width
            height: win.validationExpanded ? 78 : 43
            color: Look.previewGround
            Rectangle { width: parent.width; height: 1; color: Look.previewRule }
            Item {
                width: parent.width
                height: 43
                Glyph {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 1
                    name: win.validationExpanded ? "chevronDown" : "chevronRight"
                    size: 11
                    color: Look.dark ? "#a5a5a4" : "#6e6e6e"
                }
                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 36.5
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    style: Theme.text.caption
                    weight: 700
                    color: Theme.color.label.secondary
                    text: qsTr("Validation Report (1 issue)")
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.validationExpanded = !win.validationExpanded
                }
            }
            Label {
                visible: win.validationExpanded
                anchors.left: parent.left
                anchors.leftMargin: 34
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 44
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Duplicate font: a version of \"%1\" is already installed.").arg(win.told.family)
            }
        }

        // The buttons' bar.
        Rectangle {
            id: footerBar
            y: parent.height - height
            width: parent.width
            height: win.alreadyInstalled && win.validationReady ? 49 : Look.previewBar
            bottomLeftRadius: win.corner
            bottomRightRadius: win.corner
            color: Look.previewBarFill
            Rectangle { width: parent.width; height: 1; color: Look.previewRule }
            Label {
                id: failed
                visible: false
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                text: qsTr("The font couldn’t be installed.")
                color: Look.note
            }
            Row {
                visible: win.alreadyInstalled && win.validationReady && !failed.visible
                anchors.left: parent.left
                anchors.leftMargin: 16.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                spacing: 8.5
                Glyph {
                    y: 0.5
                    name: "infoRing"
                    size: 12
                    color: Theme.color.label.secondary
                }
                Label {
                    horizontalAlignment: Text.AlignLeft
                    style: Theme.text.caption
                    weight: 400
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("A version of this font is\nalready installed")
                }
            }
            Row {
                visible: win.alreadyInstalled
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                PushButton {
                    width: 86.5
                    onFooter: true
                    text: qsTr("Keep Both")
                    onClicked: win.install()
                }
                PushButton {
                    width: 50.5
                    onFooter: true
                    text: qsTr("Skip")
                    onClicked: win.close()
                }
                PushButton {
                    width: 72.5
                    onFooter: true
                    text: qsTr("Replace")
                    enabled: win.canReplace
                    onClicked: win.install()
                }
            }
            PushButton {
                visible: !win.alreadyInstalled
                anchors.right: parent.right
                anchors.rightMargin: 16
                y: 11
                width: Math.max(60, implicitWidth)
                text: qsTr("Install")
                primary: win.looksActive
                onClicked: win.install()
            }
        }
    }
}

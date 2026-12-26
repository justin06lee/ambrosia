import QtQuick
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import Preview

// Preview's Settings, from the Preview menu or ⌘,: complete macOS 27.3 Preview
// Settings (500 pt wide, 4 tabs: General 500×221, Images 500×216, PDF 500×268,
// 3D 500×180), true sRGB calibrated Dark & Light.
PreferencesWindow {
    id: settings

    readonly property Appearance appearance: Appearance {}
    dark: App.dark
    forceActive: App.active
    wide: 500
    tabPill: false
    hairline: dark ? "#383636" : "#e5e5e5"
    title: tabs[current].title
    tabs: [
        { title: "General", glyph: "gear", page: general },
        { title: "Images", glyph: "pictures", page: images },
        { title: "PDF", glyph: "page", page: pdf },
        { title: "3D", glyph: "cube", page: view3d },
    ]

    // A row's name, ending where the Mac's does, its middle at `mid`.
    component Name: Text {
        property real mid
        property real edge: 152.5
        x: edge - implicitWidth
        y: mid - height / 2 + 0.5
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        font.variableAxes: Theme.axesFor(13, settings.dark)
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 132.5
            Name { text: "Window background:"; edge: 194; mid: 32.5 }
            // The color behind a picture or a PDF's pages: a click picks one.
            Rectangle {
                id: well
                x: 203
                y: 19.5
                width: 46
                height: 26
                radius: 13
                color: settings.dark ? "#393838" : "#e6e6e6"
                Accessible.role: Accessible.Button
                Accessible.name: "Window background"
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: height / 2
                    color: Prefs.ground !== "" ? Prefs.ground : (settings.dark ? "#1e1e1e" : "#ffffff")
                    border.width: 1
                    border.color: settings.dark ? "#3f3d3d" : "#e5e5e5"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: Colors.show(Prefs.ground !== "" ? Prefs.ground : Look.ground, (color) => Prefs.ground = color.toString(), settings)
                }
            }
            Rectangle {
                x: 269
                y: 20.5
                width: 58.5
                height: 24
                radius: 7
                color: reset.pressed ? (settings.dark ? "#444343" : "#dcdcdc") : settings.dark ? "#383737" : "#ebebeb"
                Accessible.role: Accessible.Button
                Accessible.name: "Reset"
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: "Reset"
                    color: settings.colors.label.primary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    id: reset
                    anchors.fill: parent
                    onClicked: Prefs.ground = ""
                }
            }

            Name { text: "Annotations:"; edge: 194; mid: 76.5 }
            PrefCheck {
                x: 203
                y: 68.5
                dark: settings.dark
                front: settings.looksActive
                text: "Add name to annotations"
                checked: Prefs.addAnnotationName
                onToggled: Prefs.addAnnotationName = !Prefs.addAnnotationName
            }

            Name { text: "Name:"; edge: 241.5; mid: 100.5 }
            Rectangle {
                x: 250
                y: 88
                width: 157
                height: 25
                radius: 7
                color: settings.dark ? "#181818" : "#ffffff"
                border.width: nameInput.activeFocus ? 0 : 1
                border.color: (Theme.increaseContrast || Theme.showBorders) ? (settings.dark ? "#9a9a9a" : "#444444") : (settings.dark ? "#383636" : "#d9d9d9")
                opacity: Prefs.addAnnotationName ? 1 : 0.45
                Rectangle {
                    visible: nameInput.activeFocus
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: 9
                    color: "transparent"
                    border.width: 3
                    border.color: Theme.accentName === "blue" ? (settings.dark ? "#276c9b" : "#97b7fb") : Qt.alpha(Theme.accent.bg, settings.dark ? 0.55 : 0.42)
                }
                TextInput {
                    id: nameInput
                    x: 7
                    width: parent.width - 14
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    enabled: Prefs.addAnnotationName
                    text: Prefs.annotationName
                    onTextEdited: Prefs.annotationName = text
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: Theme.axesFor(13, settings.dark)
                    color: settings.colors.label.primary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: settings.colors.label.primary
                    renderType: Text.NativeRendering
                    selectByMouse: true
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onPressed: (mouse) => { mouse.accepted = true; annoNameMenu.open(); }
                    }
                    Platform.Menu {
                        id: annoNameMenu
                        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                        Platform.MenuItem { text: "Undo"; enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuItem { text: "Redo"; enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Cut"; enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuItem { text: "Copy"; enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                        Platform.MenuItem { text: "Paste"; enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: "Select All"; enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                    }
                }
            }
        }
    }
    Component {
        id: images
        Item {
            implicitHeight: 127.5
            Name { text: "When opening files:"; mid: 27.5 }
            PrefRadio {
                x: 161.5
                y: 19.5
                dark: settings.dark
                front: settings.looksActive
                text: "Open groups of files in the same window"
                chosen: !Prefs.separate
                onPicked: Prefs.separate = false
            }
            PrefRadio {
                x: 161.5
                y: 37.5
                dark: settings.dark
                front: settings.looksActive
                text: "Open each file in its own window"
                chosen: Prefs.separate
                onPicked: Prefs.separate = true
            }

            Name { text: "Define 100% scale as:"; mid: 81.5 }
            PrefRadio {
                x: 161.5
                y: 73.5
                dark: settings.dark
                front: settings.looksActive
                text: "1 image pixel equals 1 screen point"
                chosen: !Prefs.imagePrintout
                onPicked: Prefs.imagePrintout = false
            }
            PrefRadio {
                x: 161.5
                y: 91.5
                dark: settings.dark
                front: settings.looksActive
                text: "Size on screen equals size on printout"
                chosen: Prefs.imagePrintout
                onPicked: Prefs.imagePrintout = true
            }
        }
    }
    Component {
        id: pdf
        Item {
            implicitHeight: 179.5
            Name { text: "Define 100% scale as:"; mid: 27.5 }
            PrefRadio {
                x: 161.5
                y: 19.5
                dark: settings.dark
                front: settings.looksActive
                text: "1 point equals 1 screen pixel"
                chosen: !Prefs.printout
                onPicked: Prefs.printout = false
            }
            PrefRadio {
                x: 161.5
                y: 37.5
                dark: settings.dark
                front: settings.looksActive
                text: "Size on screen equals size on printout"
                chosen: Prefs.printout
                onPicked: Prefs.printout = true
            }
            Name { text: "When opening PDFs:"; mid: 84.5 }
            PrefCheck {
                x: 161.5
                y: 76.5
                dark: settings.dark
                front: settings.looksActive
                text: "Start on the last viewed page"
                checked: Prefs.lastPage
                onToggled: Prefs.lastPage = !Prefs.lastPage
            }
            Name { text: "Default View:"; mid: 108.5 }
            Text {
                x: 161.5
                y: 108.5 - height / 2
                text: "Display as"
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: Theme.axesFor(13, settings.dark)
                renderType: Text.NativeRendering
            }
            PrefPopup {
                x: 232.5
                y: 96.5
                width: 152.5
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: "Continuous Scroll", value: "continuous" },
                    { text: "Single Page", value: "single" },
                    { text: "Two Pages", value: "two" },
                ]
                current: Prefs.pdfViewMode
                onChosen: (value) => Prefs.pdfViewMode = value
            }
            Name { text: "Viewing documents:"; mid: 151.5 }
            PrefCheck {
                x: 161.5
                y: 143.5
                dark: settings.dark
                front: settings.looksActive
                text: "Use logical page numbers (e.g., “iv”)"
                checked: Prefs.logicalPages
                onToggled: Prefs.logicalPages = !Prefs.logicalPages
            }
        }
    }
    Component {
        id: view3d
        Item {
            implicitHeight: 92
            Name { text: "3D Objects:"; mid: 34; opacity: 0.5 }
            // Unavailable: 3D model viewer is not implemented in Ambrosia Preview.
            PrefCheck {
                x: 161.5
                y: 26
                dark: settings.dark
                front: settings.looksActive
                text: "Show bounding box"
                checked: false
                enabled: false // Unavailable: 3D object viewer is not implemented
            }
            Text {
                x: 181.5
                y: 48
                width: 220
                wrapMode: Text.WordWrap
                text: "Not available. 3D object viewing is not supported."
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11)
                font.variableAxes: Theme.axesFor(11, settings.dark)
                renderType: Text.NativeRendering
            }
        }
    }
}

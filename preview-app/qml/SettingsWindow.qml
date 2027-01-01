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
        { title: qsTr("General"), glyph: "gear", page: general },
        { title: qsTr("Images"), glyph: "pictures", page: images },
        { title: "PDF", glyph: "page", page: pdf },
        { title: "3D", glyph: "cube", page: view3d },
    ]

    // A row's name, ending where the Mac's does, its middle at `mid`.
    component Name: Text {
        property real mid
        property real edge: 152.5
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: edge - 12
        y: mid - height / 2 + 0.5
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        color: settings.colors.label.primary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13, text)
        font.variableAxes: Theme.axesFor(13, settings.dark)
        renderType: Text.NativeRendering
    }

    Component {
        id: general
        Item {
            implicitHeight: 132.5
            Name { text: qsTr("Window background:"); edge: 194; mid: 32.5 }
            // The color behind a picture or a PDF's pages: a click picks one.
            Rectangle {
                id: well
                anchors.left: parent.left
                anchors.leftMargin: 203
                y: 19.5
                width: 46
                height: 26
                radius: 13
                color: settings.dark ? "#393838" : "#e6e6e6"
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Window background")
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
                anchors.left: parent.left
                anchors.leftMargin: 269
                y: 20.5
                width: 58.5
                height: 24
                radius: 7
                color: reset.pressed ? (settings.dark ? "#444343" : "#dcdcdc") : settings.dark ? "#383737" : "#ebebeb"
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Reset")
                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 0.5
                    text: qsTr("Reset")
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

            Name { text: qsTr("Annotations:"); edge: 194; mid: 76.5 }
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 203
                y: 68.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Add name to annotations")
                checked: Prefs.addAnnotationName
                onToggled: Prefs.addAnnotationName = !Prefs.addAnnotationName
            }

            Name { text: qsTr("Name:"); edge: 241.5; mid: 100.5 }
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 250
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
                    anchors.left: parent.left
                    anchors.leftMargin: 7
                    anchors.right: parent.right
                    anchors.rightMargin: 7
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
                        Platform.MenuItem { text: qsTr("Undo"); enabled: nameInput.canUndo; onTriggered: { nameInput.undo(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuItem { text: qsTr("Redo"); enabled: nameInput.canRedo; onTriggered: { nameInput.redo(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Cut"); enabled: nameInput.selectedText.length > 0; onTriggered: { nameInput.cut(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuItem { text: qsTr("Copy"); enabled: nameInput.selectedText.length > 0; onTriggered: nameInput.copy() }
                        Platform.MenuItem { text: qsTr("Paste"); enabled: nameInput.canPaste; onTriggered: { nameInput.paste(); Prefs.annotationName = nameInput.text; } }
                        Platform.MenuSeparator {}
                        Platform.MenuItem { text: qsTr("Select All"); enabled: nameInput.text.length > 0; onTriggered: nameInput.selectAll() }
                    }
                }
            }
        }
    }
    Component {
        id: images
        Item {
            implicitHeight: 127.5
            Name { text: qsTr("When opening files:"); mid: 27.5 }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 19.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Open groups of files in the same window")
                chosen: !Prefs.separate
                onPicked: Prefs.separate = false
            }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 37.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Open each file in its own window")
                chosen: Prefs.separate
                onPicked: Prefs.separate = true
            }

            Name { text: qsTr("Define 100% scale as:"); mid: 81.5 }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 73.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("1 image pixel equals 1 screen point")
                chosen: !Prefs.imagePrintout
                onPicked: Prefs.imagePrintout = false
            }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 91.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Size on screen equals size on printout")
                chosen: Prefs.imagePrintout
                onPicked: Prefs.imagePrintout = true
            }
        }
    }
    Component {
        id: pdf
        Item {
            implicitHeight: 179.5
            Name { text: qsTr("Define 100% scale as:"); mid: 27.5 }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 19.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("1 point equals 1 screen pixel")
                chosen: !Prefs.printout
                onPicked: Prefs.printout = false
            }
            PrefRadio {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 37.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Size on screen equals size on printout")
                chosen: Prefs.printout
                onPicked: Prefs.printout = true
            }
            Name { text: qsTr("When opening PDFs:"); mid: 84.5 }
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 76.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Start on the last viewed page")
                checked: Prefs.lastPage
                onToggled: Prefs.lastPage = !Prefs.lastPage
            }
            Name { text: qsTr("Default View:"); mid: 108.5 }
            Text {
                id: displayAsLbl
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 108.5 - height / 2
                text: qsTr("Display as")
                color: settings.colors.label.primary
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: Theme.axesFor(13, settings.dark)
                renderType: Text.NativeRendering
            }
            PrefPopup {
                anchors.left: displayAsLbl.right
                anchors.leftMargin: 8
                y: 96.5
                width: 152.5
                dark: settings.dark
                color: settings.dark ? "#353333" : "#ebebeb"
                items: [
                    { text: qsTr("Continuous Scroll"), value: "continuous" },
                    { text: qsTr("Single Page"), value: "single" },
                    { text: qsTr("Two Pages"), value: "two" },
                ]
                current: Prefs.pdfViewMode
                onChosen: (value) => Prefs.pdfViewMode = value
            }
            Name { text: qsTr("Viewing documents:"); mid: 151.5 }
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 143.5
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Use logical page numbers (e.g., “iv”)")
                checked: Prefs.logicalPages
                onToggled: Prefs.logicalPages = !Prefs.logicalPages
            }
        }
    }
    Component {
        id: view3d
        Item {
            implicitHeight: 92
            Name { text: qsTr("3D Objects:"); mid: 34; opacity: 0.5 }
            // Unavailable: 3D model viewer is not implemented in Ambrosia Preview.
            PrefCheck {
                anchors.left: parent.left
                anchors.leftMargin: 161.5
                y: 26
                dark: settings.dark
                front: settings.looksActive
                text: qsTr("Show bounding box")
                checked: false
                enabled: false // Unavailable: 3D object viewer is not implemented
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 181.5
                y: 48
                width: 220
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Not available. 3D object viewing is not supported.")
                color: settings.colors.label.secondary
                opacity: 0.65
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: Theme.axesFor(11, settings.dark)
                renderType: Text.NativeRendering
            }
        }
    }
}

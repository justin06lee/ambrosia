import QtQuick
import Ambrosia

// Photos Settings General preference pane, pixel-matched to macOS 27.3
// Photos' IPXGeneralPreferences.nib (580×657 pt).
Rectangle {
    id: root

    implicitWidth: 580
    implicitHeight: 657
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#2b2929" : "#f7f7f7"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string libraryPath: "~/Pictures/Photos Library"
    property string spotlightNote: "This Library isn’t searchable in Spotlight."
    property bool passwordToUnlock: true
    property bool autoplayVideos: true
    property bool showRatingControls: false
    property bool viewFullHdr: false
    property bool showFeaturedContent: true
    property bool showHolidayEvents: true
    property bool showMemoriesNotification: true
    property bool copyItemsToLibrary: true
    property bool includeLocation: true
    property string memoriesOrientation: "Landscape"
    property string memoriesAspect: "16:9"
    property bool enhancedVisualSearch: true

    signal showInFinderClicked()
    signal useAsSystemLibraryClicked()
    signal resetMemoriesClicked()
    signal resetPeopleClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color pathInk: dark ? "#9c9c9c" : "#666666"
    readonly property color ctrlFill: dark ? "#3b3939" : "#e6e6e6"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403e3e" : "#dfdfdf"
    readonly property color checkOnFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : (dark ? "#4c4b4b" : "#d5d5d5")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    component PhCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 193.5; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: parent.checked ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: parent.parent.checked
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.toggled() }
    }

    component PhButton: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    component PhPopup: Rectangle {
        property string label: ""
        signal clicked()
        height: 24; radius: 7
        color: root.ctrlFill
        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: parent.label
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    // Library Location
    Text { x: 80; y: 23.5; width: 105.5; height: 16; text: "Library Location:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 201; y: 25.5; width: 11; height: 13; radius: 2
        color: root.dark ? "#b4b4b4" : "#8c8c8c"
    }
    Text {
        x: 218; y: 23.5; width: 320; height: 16
        text: root.libraryPath
        color: root.pathInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideMiddle
    }
    Text { x: 193.5; y: 45; width: 350; height: 14; text: root.spotlightNote; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    PhButton { x: 193.5; y: 67; width: 113.5; label: "Show in Finder"; onClicked: root.showInFinderClicked() }
    PhButton { x: 315; y: 67; width: 198.5; label: "Use as System Photo Library"; onClicked: root.useAsSystemLibraryClicked() }

    // Privacy
    Text { x: 133.5; y: 108.5; width: 52; height: 16; text: "Privacy:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 108; width: 220; label: "Use Password to Unlock"; checked: root.passwordToUnlock; onToggled: root.passwordToUnlock = !root.passwordToUnlock }
    Text { x: 193.5; y: 127; width: root.dark ? 372 : 360; height: 28; text: "Hidden and Recently Deleted albums will require authentication to access their contents."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap }

    // Photos & HDR
    Text { x: 135; y: 172.5; width: 50.5; height: 16; text: "Photos:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 172; width: 240; label: "Autoplay Videos and Live Photos"; checked: root.autoplayVideos; onToggled: root.autoplayVideos = !root.autoplayVideos }
    PhCheck { y: 196; width: 200; label: "Show Rating Controls"; checked: root.showRatingControls; onToggled: root.showRatingControls = !root.showRatingControls }

    Text { x: 150; y: 220.5; width: 35.5; height: 16; text: "HDR:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 220; width: 160; label: "View Full HDR"; checked: root.viewFullHdr; onToggled: root.viewFullHdr = !root.viewFullHdr }
    Text { x: 193.5; y: 239; width: root.dark ? 386 : 376; height: 28; text: "Automatically adjust the display to show the complete dynamic range (HDR) of photos."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap }

    // Memories
    Text { x: 118; y: 284.5; width: 67.5; height: 16; text: "Memories:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 284; width: 200; label: "Show Featured Content"; checked: root.showFeaturedContent; onToggled: root.showFeaturedContent = !root.showFeaturedContent }
    PhCheck { y: 308; width: 200; label: "Show Holiday Events"; checked: root.showHolidayEvents; onToggled: root.showHolidayEvents = !root.showHolidayEvents }
    PhCheck { y: 332; width: 220; label: "Show Memories Notification"; checked: root.showMemoriesNotification; onToggled: root.showMemoriesNotification = !root.showMemoriesNotification }
    PhButton { x: 193.5; y: 356; width: 190.5; label: "Reset Suggested Memories"; onClicked: root.resetMemoriesClicked() }
    PhButton { x: 193.5; y: 388; width: 215; label: "Reset Suggested People & Pets"; onClicked: root.resetPeopleClicked() }

    // Importing
    Text { x: 119; y: 429.5; width: 66.5; height: 16; text: "Importing:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 429; width: 240; label: "Copy items to the Photos library"; checked: root.copyItemsToLibrary; onToggled: root.copyItemsToLibrary = !root.copyItemsToLibrary }
    Text { x: 193.5; y: 448; width: 350; height: 14; text: "Only items copied to the library will upload to iCloud Photos."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }

    // Sharing
    Text { x: 131; y: 479.5; width: 54.5; height: 16; text: "Sharing:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 479; width: 220; label: "Include location information"; checked: root.includeLocation; onToggled: root.includeLocation = !root.includeLocation }
    Text { x: 189.5; y: 507.5; width: 67.5; height: 16; text: "Memories:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhPopup { x: 265; y: 503; width: 114; label: root.memoriesOrientation }
    PhPopup { x: 387; y: 503; width: 86; label: root.memoriesAspect }

    // Search
    Text { x: 135.5; y: 544.5; width: 50; height: 16; text: "Search:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    PhCheck { y: 544; width: 200; label: "Enhanced Visual Search"; checked: root.enhancedVisualSearch; onToggled: root.enhancedVisualSearch = !root.enhancedVisualSearch }
    Text { x: 193.5; y: 563; width: root.dark ? 386 : 382; height: 42; text: "Allow Photos to privately match places in your photos with a global index maintained by Apple so you can search by almost any landmark or point of interest."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 14; wrapMode: Text.Wrap }
}

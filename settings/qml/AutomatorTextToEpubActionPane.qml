import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string bookTitle: ""
    property string authorName: ""
    property string saveAsName: ""
    property string wherePath: ""
    property string coverImagePath: ""
    property string mediaPlacement: "One Per Chapter (End)"
    property var mediaPlacementChoices: ["One Per Chapter (End)", "One Per Chapter (Beginning)", "After Chapter Heading", "End of Book"]
    property bool scaleImages: true
    property var mediaItems: []
    property int selectedIndex: -1

    signal addMediaRequested()
    signal removeMediaRequested(int index)

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnInk: dark ? "#605f5f" : "#b7b7b7"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color tblBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tblAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblTopEdge: dark ? "#222222" : "#fbfbfb"
    readonly property color hdrRule: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color hdrDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color countInk: matchNib ? (dark ? "#131212" : "#898989") : (dark ? "#adadad" : "#6e6e6e")

    width: 595
    height: 205
    implicitWidth: 595
    implicitHeight: 205

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Left column labels (x=8, w=49, align right, 11pt)
    Text { x: 8; y: 14; width: 49; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Title:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }
    Text { x: 8; y: 46; width: 49; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Author:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }
    Text { x: 8; y: 78; width: 49; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Save As:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }
    Text { x: 8; y: 109; width: 49; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Where:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }

    // Left column text fields (outer 1pt rim: x=62, w=207, h=24, r=6)
    Rectangle {
        x: 62; y: 9; width: 207; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; text: root.bookTitle; onTextEdited: root.bookTitle = text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk; clip: true }
    }
    Rectangle {
        x: 62; y: 41; width: 207; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; text: root.authorName; onTextEdited: root.authorName = text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk; clip: true }
    }
    Rectangle {
        x: 62; y: 73; width: 207; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; verticalAlignment: TextInput.AlignVCenter; text: root.saveAsName; onTextEdited: root.saveAsName = text; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk; clip: true }
    }

    // Reusable small popup chevron
    component SmallChev: Canvas {
        width: 12; height: 14
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.ctrlInk
            ctx.lineWidth = 1.3
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(3.3, 5.4); ctx.lineTo(6.0, 2.7); ctx.lineTo(8.7, 5.4)
            ctx.moveTo(3.3, 8.6); ctx.lineTo(6.0, 11.3); ctx.lineTo(8.7, 8.6)
            ctx.stroke()
        }
    }

    // Where popup (63, 106, 205x20)
    Rectangle {
        x: 63; y: 106; width: 205; height: 20; radius: 5
        color: whereMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.wherePath; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        SmallChev { x: parent.width - 17; y: 3 }
        MouseArea { id: whereMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    // Right column labels (x=314, w=73.5, align right, 11pt)
    Text { x: 314; y: 14; width: 73.5; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Cover Image:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }
    Text { x: 314; y: 44; width: 73.5; height: 14; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Place Media:"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.primaryInk }

    // Cover Image popup (393.5, 11, 191x20)
    Rectangle {
        x: 393.5; y: 11; width: 191; height: 20; radius: 5
        color: coverMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.coverImagePath; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        SmallChev { x: parent.width - 17; y: 3 }
        MouseArea { id: coverMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor }
    }

    // Place Media popup (393.5, 41, 191x20)
    Rectangle {
        x: 393.5; y: 41; width: 191; height: 20; radius: 5
        color: mediaMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.mediaPlacement; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        SmallChev { x: parent.width - 17; y: 3 }
        MouseArea {
            id: mediaMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.mediaPlacementChoices.indexOf(root.mediaPlacement)
                root.mediaPlacement = root.mediaPlacementChoices[(idx + 1) % root.mediaPlacementChoices.length]
            }
        }
    }

    // Scale images checkbox (393.5, 71, 87.5x14, small 14x14 checkbox)
    Item {
        x: 393.5; y: 71; width: 96; height: 14
        Rectangle {
            width: 14; height: 14; radius: 3.5
            color: root.scaleImages ? root.chkOnBg : root.chkOffBg
            Canvas {
                anchors.fill: parent
                visible: root.scaleImages
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chkTick
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; text: "Scale images"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.bodyInk }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.scaleImages = !root.scaleImages }
    }

    // Media attachments table (316, 95, 269x72)
    Item {
        x: 316; y: 95; width: 269; height: 72
        // Outer border (sides & bottom #353535/#e5e5e5, top & header-left #222222/#fbfbfb)
        Rectangle { anchors.fill: parent; color: root.tblBorder }
        Rectangle { x: 0; y: 0; width: parent.width; height: 1; color: root.tblTopEdge }
        Rectangle { x: 0; y: 0; width: 1; height: 28; color: root.tblTopEdge }
        // Inner canvas (1, 1, 267x70)
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            color: root.tblBg
            clip: true

            // Header row (y=0..27)
            Rectangle { x: 23; y: 6; width: 1; height: 16; color: root.hdrDiv }
            Rectangle { x: parent.width - 1; y: 6; width: 1; height: 16; color: root.hdrDiv }
            Text {
                x: 29; y: 7
                text: "Name"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.primaryInk
            }
            // Header rule (y=27 global 123) + 0.5pt sub-rule (y=28 global 124)
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrRule }
            Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrSubRule }

            // Zebra rows (row 1 at y=44..60 global 140..156)
            Rectangle { x: 0; y: 44; width: parent.width; height: 16; color: root.tblAlt }
        }
    }

    // Add… button (316, 175, 50x20, 11pt)
    Rectangle {
        x: 316; y: 175; width: 50; height: 20; radius: 5
        color: addMa.pressed ? root.ctrlPressed : root.ctrlBg
        Text { anchors.centerIn: parent; text: "Add…"; font.family: Theme.uiFont; font.pixelSize: 11; color: root.ctrlInk }
        MouseArea { id: addMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addMediaRequested() }
    }

    // Remove button (374, 175, 62x20, disabled by default)
    Rectangle {
        x: 374; y: 175; width: 62; height: 20; radius: 5
        readonly property bool canRemove: root.selectedIndex >= 0 && !root.matchNib
        color: canRemove ? (remMa.pressed ? root.ctrlPressed : root.ctrlBg) : root.disBtnBg
        Text { anchors.centerIn: parent; text: "Remove"; font.family: Theme.uiFont; font.pixelSize: 11; color: parent.canRemove ? root.ctrlInk : root.disBtnInk }
        MouseArea { id: remMa; anchors.fill: parent; enabled: parent.canRemove; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.removeMediaRequested(root.selectedIndex) }
    }

    // Item count (544, 178, 43x14)
    Text {
        x: 546; y: 178
        text: root.mediaItems.length + (root.mediaItems.length === 1 ? " item" : " items")
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.countInk
    }
}

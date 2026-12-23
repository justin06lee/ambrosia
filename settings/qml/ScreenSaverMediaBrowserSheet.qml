import QtQuick
import Ambrosia

// Screen Saver Photo Slideshow Media Browser sheet, pixel-matched to macOS 27.3
// ScreenSaver.framework MediaBrowserPanel.nib (597×388 pt).
Rectangle {
    id: root

    implicitWidth: 597
    implicitHeight: 388
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string searchQuery: ""
    property int itemCount: 0
    color: dark ? "#242222" : "#ffffff"

    signal cancelClicked()
    signal chooseClicked()
    signal previewClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color paneFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderInk: dark ? "#adadad" : "#8a8a8a"

    Text {
        x: 23; y: 20; width: 320; height: 16
        text: "Choose a set of photos to use for the slideshow:"
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    // Media browser host container (20,54 557×270)
    Item {
        id: browserSlot
        x: 20; y: 54; width: 557; height: 270

        // Top albums outline pane (y: 0..137)
        Rectangle {
            x: 0; y: 0; width: 557; height: 137
            color: root.paneFill
        }

        // Bottom photos grid pane (y: 146..232)
        Rectangle {
            x: 0; y: 146; width: 557; height: 86
            color: root.paneFill
        }

        // Circular Play preview button (global 28.5, 292.5 -> local 8.5, 238.5)
        Rectangle {
            x: 8.5; y: 238.5; width: 31; height: 31; radius: 15.5
            color: root.dark ? "#6e6c6c" : "#f1f1f1"
            border.width: 1
            border.color: root.dark ? "#484646" : "#cbcbcb"

            Canvas {
                id: playTri
                anchors.fill: parent
                property bool dk: root.dark
                onDkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.fillStyle = dk ? "#373535" : "#bababa"
                    ctx.beginPath()
                    ctx.moveTo(11.5, 9.5)
                    ctx.lineTo(22.5, 15.5)
                    ctx.lineTo(11.5, 21.5)
                    ctx.closePath()
                    ctx.fill()
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.previewClicked() }
        }

        // Search pill (global 75, 295 388x26 -> local 55, 241)
        Rectangle {
            x: 55; y: 241; width: 388; height: 26; radius: 13
            color: root.fieldFill
            border.width: 1
            border.color: root.fieldBorder

            Canvas {
                id: mbSearchIcon
                x: 8; y: 6; width: 14; height: 14
                property color ink: root.placeholderInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.45; ctx.lineCap = "round"
                    ctx.beginPath(); ctx.arc(5.6, 5.6, 4.1, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(8.7, 8.7); ctx.lineTo(12.2, 12.2); ctx.stroke()
                }
            }

            TextInput {
                id: mbSearchInput
                x: 25; y: 5; width: 350; height: 16
                text: root.searchQuery
                onTextEdited: root.searchQuery = text
                font.family: Theme.uiFont; font.pixelSize: 13
                color: root.labelInk
                verticalAlignment: TextInput.AlignVCenter
                clip: true

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Search"
                    visible: mbSearchInput.text.length === 0
                    font.family: Theme.uiFont; font.pixelSize: 13
                    color: root.placeholderInk
                }
            }
        }

        // Item count label (global x: 528..568, y: 301 -> local x: 455, y: 247, w: 92)
        Text {
            x: 455; y: 247; width: 92; height: 14
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: root.itemCount + " items"
            font.family: Theme.uiFont; font.pixelSize: 11
            color: "#555555"
        }
    }

    // Cancel (424,344 70.5×24) & Choose (506.5,344 70.5×24)
    Rectangle {
        x: 424; y: 344; width: 70.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 506.5; y: 344; width: 70.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Choose"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chooseClicked() }
    }
}

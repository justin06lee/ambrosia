import QtQuick
import Ambrosia

// Notes Recently Deleted 30-day retention header row, pixel-matched to
// macOS 27.3 Notes' ICMNoteListRecentlyDeletedHeaderCellView.nib (276×29 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool embedded: false
    implicitWidth: 276
    implicitHeight: 29
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: embedded ? qsTr("Notes are available here for 30 days.") : "Do not localize"

    readonly property color messageInk: dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 0; y: 7.5; width: root.width; height: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.message
        color: root.messageInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
        elide: Text.ElideRight
    }
}

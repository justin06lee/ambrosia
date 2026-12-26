import QtQuick
import Ambrosia
import Settings

// A pane's page: its boxes and headings in a column 20 in from either side,
// 10 apart, scrolling under the toolbar with an overlay scroll bar while it
// moves.
Flickable {
    id: page

    required property var settings
    default property alias content: column.data
    // The header box the pane opens with, if any: while its own title is in
    // view the toolbar leaves the pane's name out, as System Settings does.
    property Item header: null
    property bool underToolbar: true
    property bool softScrollEdge: false
    readonly property real toolbarInset: underToolbar ? Look.toolbar : 0
    property real topPad: Look.headingTop
    readonly property bool scrolled: contentY > 0.5
    readonly property bool showsTitle: !header || contentY > topPad + header.y + Look.headerTitleY
    // Set while a trackpad moves the page (kit/scrolling.h): Qt's `moving`
    // is a wheel's.
    property bool scrolling: false

    contentWidth: width
    contentHeight: toolbarInset + topPad + column.implicitHeight + Look.margin
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: column
        x: Look.margin
        y: page.toolbarInset + page.topPad
        width: Look.boxWidth
        spacing: Look.boxGap
    }

    ScrollTrack {
        parent: page
        flickable: page
        active: page.moving || page.scrolling
        surface: "content"
        topPad: page.toolbarInset + 3
        bottomPad: 3
        rightPad: 3
    }
}

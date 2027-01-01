import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Ambrosia
import Photos
import "photos.mjs" as Logic

// The library by years or by months: a card for each, oldest first, with
// one of its pictures (a favorite's, where it has one) and its name over
// the picture's top. A click on a year shows its months, on a month its
// days among all the photos. It opens at its end, as the grid does.
Item {
    id: pane

    required property var window
    required property var shelf
    readonly property bool years: window.view === "years"
    readonly property var groups: {
        shelf.revision;
        Library.revision;
        return !visible ? [] : years ? shelf.years() : shelf.months();
    }
    readonly property int columns: Math.max(1, Math.min(4, Math.floor((width - 2 * Look.cardEdge + Look.cardGap) / (Look.cardWant + Look.cardGap))))
    readonly property int cardWidth: Math.floor((width - 2 * Look.cardEdge - (columns - 1) * Look.cardGap) / columns)
    readonly property int cardHeight: Math.round(cardWidth * (years ? 0.75 : 0.66))

    // The first card of a year (by months), first under the bar.
    function goTo(year) {
        const at = groups.findIndex(group => group.key.startsWith(year));
        if (at < 0)
            return;
        grid.positionViewAtIndex(at, GridView.Beginning);
        // (The grid's own measure starts at originY, not always 0.)
        grid.contentY = Math.max(grid.originY - grid.topMargin, grid.contentY - Look.toolbar - 8);
    }
    property bool settled: false
    onGroupsChanged: {
        // (Shown anew, or by the other measure: at its end.)
        if (!settled && groups.length > 0) {
            settled = true;
            Qt.callLater(grid.positionViewAtEnd);
        }
    }
    onVisibleChanged: if (!visible) settled = false
    onYearsChanged: settled = false

    GridView {
        id: grid
        anchors.left: parent.left
        anchors.leftMargin: Look.cardEdge
        width: pane.columns * (pane.cardWidth + Look.cardGap)
        height: parent.height
        topMargin: Look.toolbar + 8
        bottomMargin: Look.cardEdge - Look.cardGap
        cellWidth: pane.cardWidth + Look.cardGap
        cellHeight: pane.cardHeight + Look.cardGap
        model: pane.groups
        ScrollKeeper { scopeKey: pane.years ? "years" : "months"; active: pane.settled }
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 400
        Controls.ScrollBar.vertical: ScrollThumb {
            parent: pane
            anchors.right: parent.right
            y: Look.toolbar
            height: pane.height - Look.toolbar
        }

        delegate: Item {
            id: card
            required property var modelData
            width: grid.cellWidth
            height: grid.cellHeight
            Accessible.role: Accessible.Button
            Accessible.name: pane.years ? String(modelData.year) : Logic.months[modelData.month - 1] + " " + modelData.year

            Item {
                id: face
                width: pane.cardWidth
                height: pane.cardHeight
                scale: press.pressed ? 0.985 : 1
                Behavior on scale { NumberAnimation { duration: Theme.reduceMotion ? 0 : 120 } }
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: shape
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
                Rectangle { anchors.fill: parent; color: Look.tile }
                Image {
                    anchors.fill: parent
                    visible: card.modelData.cover !== ""
                    source: card.modelData.cover !== "" ? "image://photo/1024/" + card.modelData.cover : ""
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    retainWhileLoading: true
                }
                // Under the name the picture darkens a little: it reads
                // over a bright sky too.
                Rectangle {
                    width: parent.width
                    height: 84
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#70000000" }
                        GradientStop { position: 1; color: "#00000000" }
                    }
                }
                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    y: 12
                    spacing: 6
                    Label {
                        text: pane.years ? String(card.modelData.year) : Logic.months[card.modelData.month - 1]
                        font.pixelSize: 20
                        font.weight: 700
                        color: "white"
                    }
                    Label {
                        visible: !pane.years
                        text: String(card.modelData.year)
                        font.pixelSize: 20
                        font.weight: 300
                        color: "white"
                    }
                }
                MouseArea {
                    id: press
                    anchors.fill: parent
                    onClicked: pane.window.openGroup(card.modelData)
                }
            }
            Item {
                id: shape
                width: face.width
                height: face.height
                visible: false
                layer.enabled: true
                Rectangle { anchors.fill: parent; radius: Look.cardRadius; color: "black" }
            }
        }
    }
}

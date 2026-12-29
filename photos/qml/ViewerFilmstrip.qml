import QtQuick
import QtQuick.Effects
import Ambrosia

// macOS 27.3 Golden Gate Photos Viewer bottom thumbnail filmstrip scrubber
// (View ▸ Show/Hide Thumbnails, ⌥⌘T): floating rounded capsule showing
// adjacent library thumbnails with the active photo smoothly expanded,
// framed, and centered; supports click and drag-scrubbing across the strip.
Item {
    id: strip

    required property var model
    property int currentRow: 0
    property bool shown: true
    // Optional custom thumbnail source resolver for standalone preview sheets.
    property var sourceForKey: function(key) { return "image://photo/256/" + key; }
    signal selected(int row)

    readonly property real reservedHeight: 68
    readonly property int tileHeight: 38
    readonly property int idleWidth: 26
    readonly property int activeWidth: 50
    readonly property int activeGap: 7

    readonly property color pillBg: Theme.dark ? "#e02b2928" : "#e8f5f5f5"
    readonly property color pillRim: Theme.dark ? "#474544" : "#d8d8d8"
    readonly property color activeFrame: Theme.dark ? "#ffffff" : Theme.accent.bg
    readonly property color tileFallback: Theme.dark ? "#3b3939" : "#e3e3e6"

    readonly property int itemCount: !strip.model
        ? 0
        : (typeof strip.model.count === "number"
            ? strip.model.count
            : (typeof strip.model.length === "number" ? strip.model.length : 0))

    height: 56
    visible: opacity > 0
    opacity: shown && itemCount > 1 ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : 160; easing.type: Easing.OutCubic } }

    onCurrentRowChanged: {
        if (currentRow >= 0 && currentRow < list.count) {
            list.currentIndex = currentRow;
            list.positionViewAtIndex(currentRow, ListView.Center);
        }
    }

    readonly property real idealStripWidth: itemCount <= 0 ? 120 : ((itemCount - 1) * (idleWidth + 3) + activeWidth + activeGap * 2 + 24)

    Rectangle {
        id: capsule
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(parent.width - 32, Math.max(120, strip.idealStripWidth))
        height: 54
        radius: 14
        color: strip.pillBg
        border.width: 1
        border.color: strip.pillRim

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.42 : 0.16
            shadowBlur: 0.75
            shadowVerticalOffset: 4
            blurMax: 24
        }

        ListView {
            id: list
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            anchors.topMargin: 8
            anchors.bottomMargin: 8
            orientation: ListView.Horizontal
            spacing: 3
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: strip.visible ? strip.model : null
            currentIndex: strip.currentRow
            highlightMoveDuration: 150
            preferredHighlightBegin: width / 2 - strip.activeWidth / 2
            preferredHighlightEnd: width / 2 + strip.activeWidth / 2
            highlightRangeMode: ListView.ApplyRange

            delegate: Item {
                id: cell
                required property int index
                readonly property var entry: (strip.model && typeof strip.model.get === "function")
                    ? strip.model.get(index)
                    : (strip.model && index >= 0 && index < strip.model.length ? strip.model[index] : null)
                readonly property bool isCurrent: index === strip.currentRow
                readonly property string itemKey: (entry && entry.key !== undefined) ? String(entry.key) : ""
                readonly property bool itemFav: !!(entry && entry.favorite)
                readonly property real itemDur: (entry && entry.duration) ? Number(entry.duration) : 0
                readonly property string itemSwatch: (entry && entry.swatch) ? String(entry.swatch) : ""

                readonly property real innerW: isCurrent ? strip.activeWidth : strip.idleWidth
                width: innerW + (isCurrent ? strip.activeGap * 2 : 0)
                height: strip.tileHeight

                Behavior on width { NumberAnimation { duration: Theme.reduceMotion ? 0 : 140; easing.type: Easing.OutCubic } }

                Rectangle {
                    id: thumbBox
                    anchors.centerIn: parent
                    width: cell.innerW
                    height: strip.tileHeight
                    radius: cell.isCurrent ? 6 : 4
                    color: cell.itemSwatch !== "" ? cell.itemSwatch : strip.tileFallback
                    clip: true

                    Image {
                        anchors.fill: parent
                        visible: strip.visible && cell.itemKey !== ""
                        source: strip.visible && cell.itemKey !== "" ? strip.sourceForKey(cell.itemKey) : ""
                        sourceSize: Qt.size(160, 160)
                        asynchronous: true
                        cache: true
                        fillMode: Image.PreserveAspectCrop
                        mipmap: true
                    }

                    // Subtle video indicator dot in bottom-right
                    Rectangle {
                        visible: cell.itemDur > 0
                        width: 12
                        height: 12
                        radius: 6
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 3
                        color: "#b0000000"
                        Canvas {
                            anchors.fill: parent
                            onPaint: {
                                var ctx = getContext("2d");
                                if (!ctx) return;
                                ctx.clearRect(0, 0, width, height);
                                ctx.fillStyle = "#ffffff";
                                ctx.beginPath();
                                ctx.moveTo(4.6, 3.2);
                                ctx.lineTo(9.2, 6.0);
                                ctx.lineTo(4.6, 8.8);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }
                    }

                    // Subtle favorite heart pip in bottom-left
                    Canvas {
                        visible: cell.itemFav
                        width: 10
                        height: 10
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: 3
                        onPaint: {
                            var ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.fillStyle = "#ffffff";
                            ctx.beginPath();
                            ctx.moveTo(5.0, 8.6);
                            ctx.bezierCurveTo(1.2, 6.0, 1.0, 3.2, 2.8, 2.2);
                            ctx.bezierCurveTo(4.0, 1.6, 4.8, 2.5, 5.0, 3.1);
                            ctx.bezierCurveTo(5.2, 2.5, 6.0, 1.6, 7.2, 2.2);
                            ctx.bezierCurveTo(9.0, 3.2, 8.8, 6.0, 5.0, 8.6);
                            ctx.closePath();
                            ctx.fill();
                        }
                    }

                    // Crisp active selection frame overlay
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "transparent"
                        border.width: cell.isCurrent ? 2 : 0.5
                        border.color: cell.isCurrent ? strip.activeFrame : (Theme.dark ? "#26ffffff" : "#18000000")
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: strip.selected(cell.index)
                }
            }
        }
    }
}

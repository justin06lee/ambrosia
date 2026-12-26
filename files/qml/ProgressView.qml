import QtQuick
import Ambrosia

// Finder's Copy / Move progress surface, pixel-matched to macOS 27.3 Golden Gate
// (unified 404×88 pt card for 1 job, no separate titlebar/hairline, red/yellow
// traffic lights with disabled zoom light, 22×28 pt document icon, 8 pt bar,
// 11 pt circular stop button).
Rectangle {
    id: card

    property var window: ({ looksActive: true })
    property var jobsModel: null
    property var onStop: null
    property bool animateIndeterminate: true

    width: Finder.progressWidth
    height: Finder.progressTitleBar + Math.max(1, jobsModel ? (jobsModel.count !== undefined ? jobsModel.count : jobsModel.length) : 1) * Finder.progressRow
    radius: Finder.infoRadius
    color: Finder.progressGround
    border.width: Theme.dark ? 1 : 0
    border.color: Finder.progressBorder

    // Drag region across the top bar (no separate fill, rule, or title text in macOS 27.3).
    Item {
        width: parent.width
        height: Finder.progressTitleBar + 8
        DragHandler {
            target: null
            onActiveChanged: if (active && card.window && card.window.startSystemMove) card.window.startSystemMove()
        }
        TrafficLights {
            x: 9
            y: 9
            window: card.window
            zoomEnabled: false
        }
    }

    Column {
        y: Finder.progressTitleBar
        width: parent.width

        Repeater {
            model: card.jobsModel
            Item {
                id: row
                required property int index
                required property var modelData
                readonly property string jobTitle: (typeof model !== "undefined" && model && model.title !== undefined) ? model.title : (modelData && modelData.title ? modelData.title : "")
                readonly property string jobDetail: (typeof model !== "undefined" && model && model.detail !== undefined) ? model.detail : (modelData && modelData.detail ? modelData.detail : "")
                readonly property real jobFraction: (typeof model !== "undefined" && model && model.fraction !== undefined) ? model.fraction : (modelData && modelData.fraction !== undefined ? modelData.fraction : 0)
                readonly property real pillStart: (modelData && modelData.pillStart !== undefined) ? modelData.pillStart : -1
                readonly property real pillWidth: (modelData && modelData.pillWidth !== undefined) ? modelData.pillWidth : -1

                width: parent.width
                height: Finder.progressRow

                Rectangle {
                    visible: row.index > 0
                    x: 16
                    width: parent.width - 32
                    height: 0.5
                    color: Finder.infoRule
                }

                // Crisp vector folded-corner document icon (x=23, y=18 -> window y=42, 22×28 pt).
                Canvas {
                    x: 23
                    y: 18
                    width: 22
                    height: 28
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        const fold = 7;
                        const r = 2;
                        // Page body with top-right fold
                        ctx.beginPath();
                        ctx.moveTo(r, 0.5);
                        ctx.lineTo(width - fold, 0.5);
                        ctx.lineTo(width - 0.5, fold);
                        ctx.lineTo(width - 0.5, height - r - 0.5);
                        ctx.quadraticCurveTo(width - 0.5, height - 0.5, width - r - 0.5, height - 0.5);
                        ctx.lineTo(r + 0.5, height - 0.5);
                        ctx.quadraticCurveTo(0.5, height - 0.5, 0.5, height - r - 0.5);
                        ctx.lineTo(0.5, r + 0.5);
                        ctx.quadraticCurveTo(0.5, 0.5, r + 0.5, 0.5);
                        ctx.closePath();
                        const g = ctx.createLinearGradient(0, 0, 0, height);
                        g.addColorStop(0, "#f5f5f5");
                        g.addColorStop(1, "#ebebeb");
                        ctx.fillStyle = g;
                        ctx.fill();
                        ctx.strokeStyle = "#cfcfcf";
                        ctx.lineWidth = 0.75;
                        ctx.stroke();
                        // Folded corner triangle
                        ctx.beginPath();
                        ctx.moveTo(width - fold, 0.5);
                        ctx.lineTo(width - fold, fold);
                        ctx.lineTo(width - 0.5, fold);
                        ctx.closePath();
                        ctx.fillStyle = "#ffffff";
                        ctx.fill();
                        ctx.strokeStyle = "#d5d5d5";
                        ctx.stroke();
                    }
                }

                // Operation title ("Copying “Archive.bin” to “DestVol”", x=62, y=10.5 -> window y=34.5, 11pt Regular).
                Text {
                    x: Finder.progressMargin
                    y: 10.5
                    width: parent.width - x - 20
                    text: row.jobTitle
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11)
                    font.variableAxes: Theme.axesFor(11, Theme.dark)
                    color: Finder.progressTitleInk
                    elide: Text.ElideMiddle
                    renderType: Text.NativeRendering
                }

                // Progress bar track (x=62, y=28 -> window y=52, 309×8 pt, r=4).
                Rectangle {
                    id: track
                    x: Finder.progressMargin
                    y: 28
                    width: stop.x - 9 - x
                    height: Finder.progressBar
                    radius: height / 2
                    color: Finder.progressTrack
                    border.width: 0.5
                    border.color: Finder.progressTrackRim
                    clip: true

                    Rectangle {
                        id: fill
                        readonly property bool sliding: row.jobFraction < 0
                        x: row.pillStart >= 0 ? row.pillStart : 0
                        width: row.pillWidth >= 0 ? row.pillWidth
                             : (sliding ? parent.width / 4 : Math.max(height, parent.width * Math.max(0, Math.min(1, row.jobFraction))))
                        height: parent.height
                        radius: height / 2
                        color: Finder.progressFill
                        Behavior on width {
                            enabled: row.jobFraction >= 0 && row.pillWidth < 0 && !Theme.reduceMotion
                            NumberAnimation { duration: 250 }
                        }
                        SequentialAnimation on x {
                            running: card.animateIndeterminate && fill.sliding && row.pillStart < 0 && !Theme.reduceMotion
                            loops: Animation.Infinite
                            NumberAnimation { from: 0; to: track.width * 3 / 4; duration: 900; easing.type: Easing.InOutQuad }
                            NumberAnimation { from: track.width * 3 / 4; to: 0; duration: 900; easing.type: Easing.InOutQuad }
                            onRunningChanged: if (!running && row.pillStart < 0) fill.x = 0
                        }
                    }
                }

                // Stop button (x=380, y=26.5 -> window y=50.5, 11×11 pt circle with crisp ×).
                Rectangle {
                    id: stop
                    x: parent.width - 13 - width
                    y: track.y + track.height / 2 - height / 2
                    width: Finder.progressStop
                    height: width
                    radius: width / 2
                    color: Finder.progressStopFill
                    opacity: overStop.hovered ? 0.75 : 1

                    Canvas {
                        anchors.fill: parent
                        property color ink: Finder.progressGround
                        onInkChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            if (!ctx) return;
                            ctx.clearRect(0, 0, width, height);
                            ctx.strokeStyle = ink;
                            ctx.lineWidth = 1.25;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.moveTo(3.75, 3.9); ctx.lineTo(width - 3.75, height - 3.6);
                            ctx.moveTo(width - 3.75, 3.9); ctx.lineTo(3.75, height - 3.6);
                            ctx.stroke();
                        }
                    }

                    HoverHandler { id: overStop }
                    TapHandler { onTapped: if (card.onStop) card.onStop(row.index) }
                }

                // Detail line ("1.69 GB of 2.52 GB – About 5 seconds", x=62, y=41.5 -> window y=65.5, 11pt).
                Text {
                    x: Finder.progressMargin
                    y: 41.5
                    width: parent.width - x - 20
                    text: row.jobDetail
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11)
                    font.variableAxes: Theme.axesFor(11, Theme.dark)
                    font.features: ({ "tnum": 1 })
                    color: Finder.progressDetailInk
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}

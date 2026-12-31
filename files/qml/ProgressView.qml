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
            anchors.left: parent.left
            anchors.leftMargin: 9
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
                readonly property string explicitIconKind: (typeof model !== "undefined" && model && model.iconKind !== undefined) ? model.iconKind : (modelData && modelData.iconKind ? modelData.iconKind : "")
                readonly property string jobIconKind: explicitIconKind !== "" ? explicitIconKind : inferIconKind(jobTitle)
                readonly property real pillStart: (modelData && modelData.pillStart !== undefined) ? modelData.pillStart : -1
                readonly property real pillWidth: (modelData && modelData.pillWidth !== undefined) ? modelData.pillWidth : -1

                function inferIconKind(titleText) {
                    const s = String(titleText || "");
                    if (/^(Compressing|Expanding)\b/i.test(s)) return "archive";
                    const m = s.match(/[\u201c"]([^\u201d"]+)[\u201d"]/);
                    const name = (m ? m[1] : s).toLowerCase();
                    if (/\.(zip|bin|tar|gz|tgz|bz2|xz|zst|7z|rar|cpio|cpgz|dmg|iso|pkg|cab|lha|xar)$/.test(name)) return "archive";
                    if (/\.(png|jpe?g|webp|heic|heif|gif|bmp|tiff?|svg|ico)$/.test(name)) return "image";
                    if (/\.pdf$/.test(name)) return "pdf";
                    if (/\.(mp3|m4a|flac|wav|ogg|aac|aiff|opus)$/.test(name)) return "audio";
                    if (/\.(mp4|mov|mkv|webm|avi|m4v)$/.test(name)) return "video";
                    if (/\.(txt|md|rtf|csv|json|xml|html?|qml|cpp|cc|c|hpp|h|ts|mjs|js|py|sh|rs|go|ya?ml|toml)$/.test(name)) return "text";
                    if (/\b\d+\s+items\b/i.test(s)) return "folder";
                    return "document";
                }

                width: parent.width
                height: Finder.progressRow

                Rectangle {
                    visible: row.index > 0
                    x: 16
                    width: parent.width - 32
                    height: 0.5
                    color: Finder.infoRule
                }

                // Crisp vector file-kind icon (x=23, y=18 -> window y=42, 22×28 pt),
                // drawing Ambrosia's own marks for archives, folders, images, PDFs, audio, video, text, and plain documents.
                Canvas {
                    anchors.left: parent.left
                    anchors.leftMargin: 23
                    y: 18
                    width: 22
                    height: 28
                    property string kind: row.jobIconKind
                    onKindChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        if (kind === "folder") {
                            // Original rounded folder icon centered vertically in the 22×28 slot.
                            const fy = 5.5, fh = 17, fw = 21;
                            ctx.beginPath();
                            ctx.moveTo(2.5, fy);
                            ctx.lineTo(8.5, fy);
                            ctx.lineTo(10.5, fy + 2.5);
                            ctx.lineTo(fw - 2, fy + 2.5);
                            ctx.quadraticCurveTo(fw, fy + 2.5, fw, fy + 4.5);
                            ctx.lineTo(fw, fy + fh - 2);
                            ctx.quadraticCurveTo(fw, fy + fh, fw - 2, fy + fh);
                            ctx.lineTo(2.5, fy + fh);
                            ctx.quadraticCurveTo(0.5, fy + fh, 0.5, fy + fh - 2);
                            ctx.lineTo(0.5, fy + 2);
                            ctx.quadraticCurveTo(0.5, fy, 2.5, fy);
                            ctx.closePath();
                            const fg = ctx.createLinearGradient(0, fy, 0, fy + fh);
                            fg.addColorStop(0, "#62c0ff");
                            fg.addColorStop(1, "#2f96ef");
                            ctx.fillStyle = fg;
                            ctx.fill();
                            ctx.strokeStyle = "#2682d6";
                            ctx.lineWidth = 0.7;
                            ctx.stroke();
                            return;
                        }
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

                        if (kind === "archive") {
                            // Ambrosia archive zipper pull + interlocking teeth down the page centerline.
                            const cx = width / 2;
                            ctx.fillStyle = "#8a8a8e";
                            ctx.beginPath();
                            ctx.roundedRect(cx - 2.2, 3.2, 4.4, 5.0, 1.3, 1.3);
                            ctx.fill();
                            ctx.fillStyle = "#f2f2f4";
                            ctx.fillRect(cx - 0.8, 4.5, 1.6, 1.8);
                            ctx.fillStyle = "#8a8a8e";
                            for (let zy = 9.5; zy <= 17.5; zy += 2.0) {
                                const side = (Math.round(zy / 2.0) % 2 === 0) ? -2.0 : 0.1;
                                ctx.fillRect(cx + side, zy, 1.9, 1.1);
                            }
                        } else if (kind === "image") {
                            ctx.fillStyle = "#68b5f5";
                            ctx.fillRect(4, 10, 14, 11);
                            ctx.fillStyle = "#ffd15c";
                            ctx.beginPath();
                            ctx.arc(14.5, 13, 1.6, 0, Math.PI * 2);
                            ctx.fill();
                            ctx.fillStyle = "#3c9a6e";
                            ctx.beginPath();
                            ctx.moveTo(4, 21); ctx.lineTo(9, 15); ctx.lineTo(13, 19); ctx.lineTo(15.5, 16.5); ctx.lineTo(18, 21);
                            ctx.closePath();
                            ctx.fill();
                        } else if (kind === "pdf") {
                            ctx.fillStyle = "#d93b32";
                            ctx.fillRect(3.5, 11, 15, 5.5);
                            ctx.fillStyle = "#c2c2c6";
                            ctx.fillRect(4.5, 19, 13, 1.2);
                            ctx.fillRect(4.5, 21.5, 9.5, 1.2);
                        } else if (kind === "audio") {
                            ctx.strokeStyle = "#d6456b";
                            ctx.fillStyle = "#d6456b";
                            ctx.lineWidth = 1.4;
                            ctx.beginPath();
                            ctx.moveTo(9, 19.5); ctx.lineTo(9, 12.5); ctx.lineTo(15, 11.2); ctx.lineTo(15, 18.2);
                            ctx.stroke();
                            ctx.beginPath(); ctx.arc(7.6, 19.8, 1.7, 0, Math.PI * 2); ctx.fill();
                            ctx.beginPath(); ctx.arc(13.6, 18.5, 1.7, 0, Math.PI * 2); ctx.fill();
                        } else if (kind === "video") {
                            ctx.fillStyle = "#4c5468";
                            ctx.beginPath();
                            ctx.roundedRect(3.5, 10.5, 15, 10.5, 2, 2);
                            ctx.fill();
                            ctx.fillStyle = "#ffffff";
                            ctx.beginPath();
                            ctx.moveTo(9.2, 13.2); ctx.lineTo(14.2, 15.75); ctx.lineTo(9.2, 18.3);
                            ctx.closePath();
                            ctx.fill();
                        } else if (kind === "text") {
                            ctx.fillStyle = "#b5b5ba";
                            ctx.fillRect(4, 11, 13, 1.2);
                            ctx.fillRect(4, 14, 14, 1.2);
                            ctx.fillRect(4, 17, 11.5, 1.2);
                            ctx.fillRect(4, 20, 13, 1.2);
                        }
                    }
                }

                // Operation title ("Copying “Archive.bin” to “DestVol”", x=62, y=10.5 -> window y=34.5, 11pt Regular).
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.progressMargin
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    horizontalAlignment: Text.AlignLeft
                    y: 10.5
                    text: row.jobTitle
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, Theme.dark)
                    color: Finder.progressTitleInk
                    elide: Text.ElideMiddle
                    renderType: Text.NativeRendering
                }

                // Progress bar track (x=62, y=28 -> window y=52, 309×8 pt, r=4).
                Rectangle {
                    id: track
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.progressMargin
                    anchors.right: stop.left
                    anchors.rightMargin: 9
                    y: 28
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
                    anchors.right: parent.right
                    anchors.rightMargin: 13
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
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.progressMargin
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    horizontalAlignment: Text.AlignLeft
                    y: 41.5
                    text: row.jobDetail
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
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

import QtQuick
import Qt.labs.platform as Platform
import Ambrosia
import DiskUtility

// What is chosen, as Disk Utility shows it (Look.qml): its picture, name
// and the lines under it, its capacity in a box, a bar of what is on it
// with a legend, and a table of two columns. The words are disks.mjs's
// (page()).
Item {
    id: page

    required property var window
    // { title, subtitle, third, icon, capacity, caption, bar, left, right }
    property var told: null
    readonly property real inner: Math.max(1, width - Look.pad - Look.padRight)
    readonly property var parts: told?.bar ?? []
    readonly property real barWidth: Math.max(1, inner - Look.barInsetLeft - Look.barInsetRight)
    readonly property real total: parts.reduce((sum, part) => sum + part.bytes, 0)
    readonly property int legendRows: Math.max(1, Math.ceil(parts.length / perRow))
    readonly property int perRow: Math.max(1, Math.min(3, Math.floor((inner + 12) / 220)))
    readonly property real legendCol: (inner + 4) / perRow
    readonly property real tableY: Look.legendY + (legendRows - 1) * Look.legendRow + Look.tableAfterLegend
    readonly property int rows: Math.max(told?.left.length ?? 0, told?.right.length ?? 0)
    readonly property bool isRtl: LayoutMirroring.enabled

    function localizeSize(text) {
        const s = String(text ?? "");
        if (s === "Zero KB") return qsTr("Zero KB");
        if (s === "1 byte") return qsTr("1 byte");
        const m = /^(\d+) bytes$/.exec(s);
        if (m) return qsTr("%1 bytes").arg(m[1]);
        return s;
    }
    function localizeKind(text) {
        if (!text) return "";
        const s = String(text);
        if (s === "Zero KB" || s === "1 byte" || /^\d+ bytes$/.test(s))
            return localizeSize(s);
        if (s === "Logical Volume" || s === "Disk Image" || s === "Disk Image Volume")
            return qsTr(s);
        const m = s.match(/^(.+?)\s+(Internal|External)\s+Physical\s+(Disk|Volume)$/);
        if (m) {
            const bus = qsTr(m[1]);
            if (m[2] === "Internal" && m[3] === "Disk") return qsTr("%1 Internal Physical Disk").arg(bus);
            if (m[2] === "Internal" && m[3] === "Volume") return qsTr("%1 Internal Physical Volume").arg(bus);
            if (m[2] === "External" && m[3] === "Disk") return qsTr("%1 External Physical Disk").arg(bus);
            return qsTr("%1 External Physical Volume").arg(bus);
        }
        return qsTr(s);
    }
    function localizeSubtitle(text) {
        if (!text) return "";
        const s = String(text);
        const sep = " • ";
        const idx = s.indexOf(sep);
        if (idx < 0) return localizeKind(s);
        const left = localizeKind(s.slice(0, idx));
        let right = s.slice(idx + sep.length);
        if (right.endsWith(" (Encrypted)"))
            right = qsTr("%1 (Encrypted)").arg(qsTr(right.slice(0, -" (Encrypted)".length)));
        else
            right = qsTr(right);
        return left + sep + right;
    }

    visible: told !== null
    Accessible.role: Accessible.Pane
    Accessible.name: page.told?.title ?? qsTr("Disk details")

    DiskIcon {
        anchors.left: parent.left
        anchors.leftMargin: Look.pad
        y: Look.iconY
        kind: page.told?.icon ?? "internal"
        system: page.told?.system ?? false
    }
    Label {
        id: title
        anchors.left: parent.left
        anchors.leftMargin: Look.titleX
        anchors.right: box.left
        anchors.rightMargin: 16
        horizontalAlignment: Text.AlignLeft
        y: Look.titleBase - baselineOffset
        elide: Text.ElideRight
        text: page.told?.title === "Untitled" ? qsTr("Untitled")
            : page.told?.title === "Disk Image Media" ? qsTr("Disk Image Media")
            : (page.told?.title ?? "")
        textFormat: Text.PlainText
        font.pixelSize: 24
        font.weight: 700
        font.letterSpacing: Theme.hasArabicScript(text) ? 0 : -0.2
        color: Look.text
    }
    Label {
        anchors.left: title.left
        anchors.right: title.right
        horizontalAlignment: Text.AlignLeft
        y: Look.subtitleBase - baselineOffset
        elide: Text.ElideRight
        text: page.localizeSubtitle(page.told?.subtitle ?? "")
        font.pixelSize: 13
        font.weight: 400
        color: Look.note
    }
    Label {
        anchors.left: title.left
        anchors.right: title.right
        horizontalAlignment: Text.AlignLeft
        y: Look.thirdBase - baselineOffset
        elide: Text.ElideRight
        text: page.told?.third ?? ""
        font.pixelSize: 11
        font.weight: 400
        color: Look.note
    }

    // The capacity, in its box.
    Rectangle {
        id: box
        anchors.right: parent.right
        anchors.rightMargin: Look.padRight
        y: Look.boxY
        width: Look.boxWidth
        height: Look.boxHeight
        radius: 4
        color: "transparent"
        border.width: 1
        border.color: Look.boxRim
        Label {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1
            text: page.localizeSize(page.told?.capacity ?? "")
            font.pixelSize: 18
            font.weight: 400
            color: Look.note
        }
    }
    Label {
        visible: text !== ""
        anchors.left: box.left
        anchors.right: box.right
        y: box.y + box.height + 2.0
        horizontalAlignment: Text.AlignHCenter
        text: page.told?.caption ?? ""
        font.pixelSize: 9
        font.weight: 500
        font.capitalization: Font.AllUppercase
        color: Look.note
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: Look.pad
        y: Look.ruleY
        width: page.inner
        height: 1
        color: Look.rule
    }

    // The bar: each part as wide as its share, none too thin to see; the
    // first and last take the bar's round ends.
    Item {
        id: bar
        anchors.left: parent.left
        anchors.leftMargin: Look.pad + Look.barInsetLeft
        y: Look.barY
        width: page.barWidth
        height: Look.barHeight
        Accessible.role: Accessible.ProgressBar
        Accessible.name: qsTr("Storage usage")

        // Each part's width: its share, but at least 8, the rest shrunk to
        // make room.
        readonly property var widths: {
            const parts = page.parts;
            if (parts.length === 0 || !(page.total > 0))
                return parts.map(() => width / Math.max(1, parts.length));
            const least = 8;
            let widths = parts.map(part => part.bytes > 0 ? Math.max(least, width * part.bytes / page.total) : 0);
            const over = widths.reduce((sum, w) => sum + w, 0) - width;
            if (over > 0) {
                const roomy = widths.reduce((sum, w) => sum + (w > least ? w - least : 0), 0);
                widths = widths.map(w => w > least && roomy > 0 ? w - over * (w - least) / roomy : w);
            }
            return widths;
        }
        // Full-width Free track underneath so colored segments never double-border against Free.
        Rectangle {
            anchors.fill: parent
            radius: 5
            color: Look.tableFill
            border.width: 1
            border.color: Look.tableRim
        }
        Repeater {
            model: page.parts
            Item {
                required property var modelData
                required property int index
                readonly property bool isFree: modelData.color === "free"
                readonly property bool first: bar.widths.slice(0, index).every(w => w === 0)
                readonly property bool last: bar.widths.slice(index + 1).every(w => w === 0)
                readonly property real rawX: bar.widths.slice(0, index).reduce((sum, w) => sum + w, 0)
                readonly property real rawEnd: rawX + (bar.widths[index] ?? 0)
                anchors.left: parent.left
                anchors.leftMargin: Math.round(rawX)
                width: Math.max(0, Math.round(rawEnd) - Math.round(rawX))
                height: bar.height
                visible: !isFree && width > 0

                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: (page.isRtl ? parent.last : parent.first) ? 5 : 0
                    bottomLeftRadius: (page.isRtl ? parent.last : parent.first) ? 5 : 0
                    topRightRadius: (page.isRtl ? parent.first : parent.last) ? 5 : 0
                    bottomRightRadius: (page.isRtl ? parent.first : parent.last) ? 5 : 0
                    color: Look.partFill(parent.modelData.color)
                    border.width: Look.dark || parent.first || parent.last ? 1 : 0
                    border.color: Look.partLine(parent.modelData.color)
                }
                // In Light mode, macOS draws only top/bottom 1 pt borders on middle segments (no vertical seam lines).
                Rectangle {
                    visible: !Look.dark && !parent.first && !parent.last
                    width: parent.width; height: 1
                    color: Look.partLine(parent.modelData.color)
                }
                Rectangle {
                    visible: !Look.dark && !parent.first && !parent.last
                    y: parent.height - 1; width: parent.width; height: 1
                    color: Look.partLine(parent.modelData.color)
                }
                // In Light mode, cover the trailing seam border of a non-last first segment cleanly.
                Rectangle {
                    visible: !Look.dark && parent.first && !parent.last
                    anchors.right: parent.right; y: 1; width: 1; height: parent.height - 2
                    color: Look.partFill(parent.modelData.color)
                }
                // In Dark mode, overlap by 1 pt on the leading side of subsequent non-free segments so adjacent
                // segments share one single 1 pt border instead of a 2 pt double seam.
                Rectangle {
                    visible: Look.dark && !parent.first
                    anchors.left: parent.left; anchors.leftMargin: -1; y: 0; width: 1; height: parent.height
                    color: Look.partLine(parent.modelData.color)
                }
            }
        }
    }

    // The legend: a square of each part's color, its name, its size.
    Repeater {
        model: page.parts
        Item {
            required property var modelData
            required property int index
            anchors.left: parent.left
            anchors.leftMargin: Look.pad + Look.barInsetLeft + (index % page.perRow) * page.legendCol
            y: Look.legendY + Math.floor(index / page.perRow) * Look.legendRow
            width: page.legendCol - 12
            height: 36
            Rectangle {
                anchors.left: parent.left
                width: 10
                height: 10
                radius: 3
                color: Look.partFill(modelData.color)
                border.width: 1
                border.color: Look.partLine(modelData.color)
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                horizontalAlignment: Text.AlignLeft
                y: 6 - height / 2
                elide: Text.ElideRight
                text: qsTr(modelData.name)
                font.pixelSize: 11
                font.weight: 600
                color: Look.text
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.right: parent.right
                horizontalAlignment: Text.AlignLeft
                y: 26 - height / 2
                elide: Text.ElideRight
                text: page.localizeSize(modelData.text)
                font.pixelSize: 11
                font.weight: 400
                color: Look.faint
            }
        }
    }

    // The table.
    Rectangle {
        id: table
        anchors.left: parent.left
        anchors.leftMargin: Look.pad
        y: page.tableY
        width: page.inner
        height: page.rows * Look.tableRow + 1
        radius: 4
        color: Look.tableFill
        border.width: 1
        border.color: Look.tableRim
        readonly property real half: Math.round(width / 2)

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: table.half - 1.5
            y: 10
            width: 1
            height: parent.height - 20
            color: Look.tableRim
        }
        Repeater {
            model: [page.told?.left ?? [], page.told?.right ?? []]
            Item {
                id: column
                required property var modelData
                required property int index
                anchors.left: parent.left
                anchors.leftMargin: index === 0 ? 0 : table.half
                width: index === 0 ? table.half : table.width - table.half
                height: table.height
                Repeater {
                    model: column.modelData
                    Item {
                        id: row
                        required property var modelData
                        required property int index
                        y: 1 + index * Look.tableRow
                        width: column.width
                        height: Look.tableRow
                        Label {
                            id: name
                            anchors.left: parent.left
                            anchors.leftMargin: column.index === 0 ? Look.tablePad : Look.tablePad - 0.5
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            horizontalAlignment: Text.AlignLeft
                            text: qsTr(row.modelData[0])
                            font.pixelSize: 11
                            font.weight: 400
                            color: Look.text
                        }
                        Label {
                            anchors.left: name.right
                            anchors.leftMargin: 6
                            anchors.right: parent.right
                            anchors.rightMargin: Look.tablePad
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 0.5
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                            text: page.localizeKind(row.modelData[1])
                            textFormat: Text.PlainText
                            font.pixelSize: 11
                            font.weight: 400
                            color: Look.text
                        }
                        // The rule under it, short of the edges and of the
                        // middle.
                        Rectangle {
                            visible: row.index < column.modelData.length - 1
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            y: parent.height
                            height: 1
                            color: Look.tableRim
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: {
                                rowMenu.fieldName = String(row.modelData[0] ?? "").replace(/:$/, "");
                                rowMenu.fieldValue = String(row.modelData[1] ?? "");
                                rowMenu.open();
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: rowMenu
        property string fieldName: ""
        property string fieldValue: ""
        onAboutToShow: page.window.menusOpen += 1
        onAboutToHide: page.window.menusOpen = Math.max(0, page.window.menusOpen - 1)
        Platform.MenuItem {
            text: rowMenu.fieldValue !== "" ? qsTr("Copy “%1”").arg((rowMenu.fieldValue.length > 36 ? rowMenu.fieldValue.slice(0, 35) + "…" : rowMenu.fieldValue).replace(/&/g, "&&")) : qsTr("Copy Value")
            enabled: rowMenu.fieldValue !== ""
            onTriggered: App.copyText(rowMenu.fieldValue)
        }
        Platform.MenuItem {
            text: qsTr("Copy Row")
            enabled: rowMenu.fieldName !== "" && rowMenu.fieldValue !== ""
            onTriggered: App.copyText(rowMenu.fieldName + ": " + rowMenu.fieldValue)
        }
        Platform.MenuItem {
            visible: rowMenu.fieldName.indexOf("Mount Point") === 0 && rowMenu.fieldValue.startsWith("/")
            text: qsTr("Show in Files")
            onTriggered: App.reveal(rowMenu.fieldValue)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Copy All Disk Info")
            enabled: page.window.item !== null
            onTriggered: page.window.copySelected()
        }
        Platform.MenuItem {
            text: qsTr("Save Disk Info…")
            enabled: page.window.item !== null
            onTriggered: page.window.saveDiskInfo()
        }
    }
}

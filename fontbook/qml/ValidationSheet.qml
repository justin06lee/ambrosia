import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import FontBook

// File ▸ Validate Selection & File ▸ Resolve Duplicates… modal sheet,
// pixel-matched to macOS 27.3 Golden Gate Font Book Font Validation (640×502 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    property bool dark: Look.dark
    // "validate" or "duplicates"
    property string mode: "validate"
    property var report: ({ passed: 0, warnings: 0, errors: 0, results: [] })
    property var duplicates: ({ count: 0, groups: [], removable: [] })

    // Live filter ("all" | "warnings" | "errors") & search query in validation mode
    property string filterMode: "all"
    property string searchQuery: ""
    property var checkedMap: ({})
    property var expandedMap: ({})
    property bool helpOpen: false

    signal resolveRequested(var files)
    signal removeCheckedRequested(var files)

    readonly property var filterChoices: [
        { text: qsTr("All"), value: "all" },
        { text: qsTr("Warnings and Errors"), value: "warnings" },
        { text: qsTr("Errors"), value: "errors" },
    ]
    readonly property string filterLabel: {
        for (let i = 0; i < filterChoices.length; ++i)
            if (filterChoices[i].value === filterMode)
                return filterChoices[i].text;
        return "All";
    }

    readonly property var filteredResults: {
        const list = (report && Array.isArray(report.results)) ? report.results : [];
        const q = searchQuery.trim().toLowerCase();
        const out = [];
        for (let i = 0; i < list.length; ++i) {
            const item = list[i];
            if (!item) continue;
            if (filterMode === "warnings" && item.status === "pass") continue;
            if (filterMode === "errors" && item.status !== "error") continue;
            if (q.length > 0) {
                const hay = (String(item.name || "") + " " + String(item.family || "") + " " + String(item.style || "")).toLowerCase();
                if (hay.indexOf(q) < 0) continue;
            }
            out.push(item);
        }
        return out;
    }

    readonly property var removableResults: {
        const out = [];
        for (let i = 0; i < filteredResults.length; ++i) {
            if (filteredResults[i] && filteredResults[i].user && filteredResults[i].file)
                out.push(filteredResults[i].file);
        }
        return out;
    }

    readonly property var checkedFiles: {
        const out = [];
        const list = (report && Array.isArray(report.results)) ? report.results : [];
        for (let i = 0; i < list.length; ++i) {
            const r = list[i];
            if (r && r.user && r.file && checkedMap[r.file])
                out.push(r.file);
        }
        return out;
    }

    readonly property bool allRemovableChecked: removableResults.length > 0 && removableResults.every(f => !!checkedMap[f])

    function openValidation(res) {
        mode = "validate";
        report = res || { passed: 0, warnings: 0, errors: 0, results: [] };
        filterMode = "all";
        searchQuery = "";
        checkedMap = Object.create(null);
        expandedMap = Object.create(null);
        helpOpen = false;
        visible = true;
    }

    function openDuplicates(dups) {
        mode = "duplicates";
        duplicates = dups || { count: 0, groups: [], removable: [] };
        searchQuery = "";
        helpOpen = false;
        visible = true;
    }

    function dismiss() {
        visible = false;
        helpOpen = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function toggleChecked(item) {
        if (!item || !item.user || !item.file)
            return;
        const next = Object.assign(Object.create(null), checkedMap);
        if (next[item.file])
            delete next[item.file];
        else
            next[item.file] = true;
        checkedMap = next;
    }

    function toggleSelectAll() {
        if (removableResults.length === 0)
            return;
        const next = Object.assign(Object.create(null), checkedMap);
        const turnOn = !allRemovableChecked;
        for (let i = 0; i < removableResults.length; ++i) {
            if (turnOn) next[removableResults[i]] = true;
            else delete next[removableResults[i]];
        }
        checkedMap = next;
    }

    function toggleExpanded(key) {
        if (!key) return;
        const next = Object.assign(Object.create(null), expandedMap);
        if (next[key]) delete next[key];
        else next[key] = true;
        expandedMap = next;
    }

    function removeChecked() {
        const files = checkedFiles.slice();
        if (files.length === 0)
            return;
        dismiss();
        removeCheckedRequested(files);
    }

    readonly property string summaryHeadline: {
        const errs = Number(report?.errors ?? 0);
        const warns = Number(report?.warnings ?? 0);
        if (errs > 0) return qsTr("Serious problems were found.");
        if (warns > 0) return qsTr("Minor problems were found.");
        return qsTr("No problems were found.");
    }

    readonly property string passedSentence: {
        const n = Number(report?.passed ?? 0);
        if (n === 1) return qsTr("1 font file passed. This file should be safe to use.");
        return qsTr("%1 font files passed. These files should be safe to use.").arg(n);
    }

    readonly property color cardBg: dark ? "#252221" : "#ffffff"
    readonly property color toolbarBg: dark ? "#2d2c2b" : "#ffffff"
    readonly property color toolbarSep: dark ? "#383634" : "#e8e8e8"
    readonly property color boxBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3d3b" : "#e9e9e9")
    readonly property color stripeFill: dark ? "#31302e" : "#f4f5f5"
    readonly property color capFill: dark ? "#4f4c4b" : "#fcfcfc"
    readonly property color capBorder: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#9a9a9a" : "#666666")
        : (dark ? "#6c6b69" : "#e4e4e4")
    readonly property color inkPrimary: dark ? "#e5e5e5" : "#1d1d1d"
    readonly property color inkTitle: dark ? "#e5e5e5" : "#4c4c4c"
    readonly property color inkDisabled: dark ? "#6e6c6a" : "#b5b5b5"
    readonly property color checkDisabledFill: dark ? "#32302e" : "#f4f4f4"
    readonly property color badgeGreen: dark ? "#2fd157" : "#34c759"
    readonly property color badgeAmber: dark ? "#ff9f0a" : "#ff9500"
    readonly property color badgeRed: dark ? "#ff453a" : "#ff3b30"

    anchors.fill: parent
    visible: false
    z: 65

    Rectangle {
        anchors.fill: parent
        color: sheet.dark ? "#4a000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible
        onActivated: sheet.dismiss()
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 640
        height: 502
        radius: 14
        color: sheet.cardBg
        clip: true
        border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        border.color: (Theme.increaseContrast || Theme.showBorders)
            ? (sheet.dark ? "#92908e" : "#6e6e6e")
            : (sheet.dark ? "#444241" : "#d8d8d8")
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.5 : 0.24
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 44
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: sheet.helpOpen = false
        }

        // Top 52 pt macOS 27.3 toolbar
        Rectangle {
            id: toolbar
            anchors.left: parent.left
            y: 0
            width: parent.width
            height: 52
            topLeftRadius: 14
            topRightRadius: 14
            color: sheet.toolbarBg

            // Traffic lights (red closes the validation sheet)
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 18
                y: 18.5
                spacing: 7.5
                Repeater {
                    model: [
                        { fill: "#ff5f57", rim: "#e0443e", action: "close" },
                        { fill: "#febc2e", rim: "#d89e24", action: "none" },
                        { fill: "#28c840", rim: "#1aab29", action: "none" },
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        width: 15.5
                        height: 15.5
                        radius: 7.75
                        color: modelData.fill
                        border.width: 0.5
                        border.color: modelData.rim
                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData.action === "close"
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: sheet.dismiss()
                        }
                    }
                }
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 108.5
                anchors.verticalCenter: parent.verticalCenter
                text: sheet.mode === "validate" ? qsTr("Font Validation") : qsTr("Manage Duplicates")
                textFormat: Text.PlainText
                font.pixelSize: 15
                font.weight: 700
                font.letterSpacing: Theme.trackingFor(15, text)
                font.variableAxes: Theme.axesFor(15, sheet.dark)
                color: sheet.inkTitle
            }

            // Filter capsule ("All" / "Warnings and Errors" / "Errors")
            Rectangle {
                id: filterCap
                visible: sheet.mode === "validate"
                anchors.left: parent.left
                anchors.leftMargin: 272.5
                y: 8
                width: 171.5
                height: 36
                radius: 18
                color: filterTap.pressed ? (sheet.dark ? "#5c5957" : "#f0f0f0") : sheet.capFill
                border.width: 0.75
                border.color: sheet.capBorder
                activeFocusOnTab: visible
                Accessible.role: Accessible.ComboBox
                Accessible.name: qsTr("Filter validation results: %1").arg(sheet.filterLabel)
                Keys.onSpacePressed: filterMenu.open(filterAnchor)
                Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } filterMenu.open(filterAnchor); }

                Item { id: filterAnchor; anchors.left: parent.left; y: parent.height + 2; width: 1; height: 1 }

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 13
                    anchors.right: parent.right
                    anchors.rightMargin: 23
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: sheet.filterLabel
                    textFormat: Text.PlainText
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                    color: sheet.inkPrimary
                }

                Shape {
                    anchors.right: parent.right
                    anchors.rightMargin: 11
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: sheet.inkPrimary
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: "M3.2 4.5L6 1.7l2.8 2.8M3.2 7.5L6 10.3l2.8-2.8" }
                    }
                }

                MouseArea {
                    id: filterTap
                    anchors.fill: parent
                    onClicked: filterMenu.open(filterAnchor)
                }

                Platform.Menu {
                    id: filterMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem {
                        text: qsTr("All")
                        checkable: true
                        checked: sheet.filterMode === "all"
                        onTriggered: sheet.filterMode = "all"
                    }
                    Platform.MenuItem {
                        text: qsTr("Warnings and Errors")
                        checkable: true
                        checked: sheet.filterMode === "warnings"
                        onTriggered: sheet.filterMode = "warnings"
                    }
                    Platform.MenuItem {
                        text: qsTr("Errors")
                        checkable: true
                        checked: sheet.filterMode === "errors"
                        onTriggered: sheet.filterMode = "errors"
                    }
                }
            }

            // Search capsule
            Rectangle {
                id: searchCap
                visible: sheet.mode === "validate"
                anchors.left: parent.left
                anchors.leftMargin: 451.5
                y: 8
                width: 180.5
                height: 36
                radius: 18
                color: sheet.capFill
                border.width: searchInput.activeFocus ? 1.5 : 0.75
                border.color: searchInput.activeFocus ? Theme.accent.bg : sheet.capBorder

                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 11.5
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: sheet.dark ? "#9c9a98" : "#808080"
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 5.8; centerY: 5.8; radiusX: 4.3; radiusY: 4.3; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeColor: sheet.dark ? "#9c9a98" : "#808080"
                        strokeWidth: 1.5
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        startX: 9.0; startY: 9.0
                        PathLine { x: 12.6; y: 12.6 }
                    }
                }

                Label {
                    visible: searchInput.text.length === 0
                    anchors.left: parent.left
                    anchors.leftMargin: 35
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Search")
                    textFormat: Text.PlainText
                    font.pixelSize: 13
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                    color: sheet.dark ? "#9c9a98" : "#808080"
                }

                TextInput {
                    id: searchInput
                    anchors.left: parent.left
                    anchors.leftMargin: 33
                    anchors.right: parent.right
                    anchors.rightMargin: text.length > 0 ? 23 : 11
                    height: parent.height
                    horizontalAlignment: TextInput.AlignLeft
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    text: sheet.searchQuery
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.letterSpacing: Theme.trackingFor(13, text)
                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                    color: sheet.inkPrimary
                    selectionColor: Theme.textHighlight
                    selectedTextColor: sheet.dark ? "#ffffff" : "#111111"
                    selectByMouse: true
                    renderType: Text.NativeRendering
                    onTextEdited: sheet.searchQuery = text
                    Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; }
                        if (text.length > 0) sheet.searchQuery = "";
                        else sheet.dismiss();
                    }
                }

                // Clear search button
                Rectangle {
                    visible: searchInput.text.length > 0
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 7
                    color: sheet.dark ? "#7d7b79" : "#a0a0a0"
                    Label {
                        anchors.centerIn: parent
                        text: "×"
                        font.pixelSize: 10
                        font.weight: 700
                        color: sheet.dark ? "#252221" : "#ffffff"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: sheet.searchQuery = ""
                    }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 0.5
                color: sheet.toolbarSep
            }
        }

        // Validation results bordered box (x=19.5..620, y=72..342 -> 600.5×270 pt)
        Rectangle {
            id: valBox
            visible: sheet.mode === "validate"
            anchors.left: parent.left
            anchors.leftMargin: 19.5
            y: 72
            width: 600.5
            height: 270
            color: sheet.cardBg
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            Flickable {
                anchors.fill: parent
                anchors.margins: 1
                contentWidth: width
                contentHeight: Math.max(height, valRowsCol.implicitHeight + 18)
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                // Background alternating rounded-pill zebra bands (every odd row, 24 pt tall)
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 9.5
                    anchors.right: parent.right
                    anchors.rightMargin: 9.5
                    y: 17
                    spacing: 0
                    Repeater {
                        model: Math.max(10, sheet.filteredResults.length)
                        delegate: Rectangle {
                            required property int index
                            width: parent.width
                            height: 24
                            radius: 6
                            color: (index % 2 === 1) ? sheet.stripeFill : "transparent"
                        }
                    }
                }

                Column {
                    id: valRowsCol
                    anchors.left: parent.left
                    anchors.leftMargin: 9.5
                    anchors.right: parent.right
                    anchors.rightMargin: 9.5
                    y: 13
                    spacing: 0

                    Repeater {
                        model: sheet.filteredResults
                        delegate: Item {
                            id: resRow
                            required property int index
                            required property var modelData
                            readonly property string rowKey: String(modelData.file || modelData.name || index)
                            readonly property bool removable: Boolean(modelData.user && modelData.file)
                            readonly property bool isChecked: Boolean(removable && sheet.checkedMap[modelData.file])
                            readonly property bool isExpanded: Boolean(sheet.expandedMap[rowKey])
                            readonly property var issueList: (modelData.issues && modelData.issues.length > 0)
                                ? modelData.issues
                                : ["No problems were found in this font."]

                            width: valRowsCol.width
                            height: 24 + (isExpanded ? (issueCol.implicitHeight + 8) : 0)

                            Item {
                                width: parent.width
                                height: 24

                                // Disclosure chevron (>)
                                Item {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 4
                                    y: 4
                                    width: 16
                                    height: 16
                                    Shape {
                                        anchors.centerIn: parent
                                        width: 8
                                        height: 8
                                        rotation: resRow.isExpanded ? 90 : (Theme.isRtl ? 180 : 0)
                                        preferredRendererType: Shape.CurveRenderer
                                        ShapePath {
                                            strokeColor: sheet.dark ? "#9c9a98" : "#6b6b6b"
                                            strokeWidth: 1.35
                                            fillColor: "transparent"
                                            capStyle: ShapePath.RoundCap
                                            joinStyle: ShapePath.RoundJoin
                                            PathSvg { path: "M2.5 1.2L5.8 4.0L2.5 6.8" }
                                        }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: sheet.toggleExpanded(resRow.rowKey)
                                    }
                                }

                                // Row checkbox (disabled for system fonts, checkable for user fonts)
                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 17
                                    y: 4.5
                                    width: 15
                                    height: 15
                                    radius: 4
                                    color: resRow.isChecked ? Theme.accent.bg
                                         : (resRow.removable ? (sheet.dark ? "#464342" : "#e5e5e5") : sheet.checkDisabledFill)
                                    Shape {
                                        anchors.centerIn: parent
                                        width: 15
                                        height: 15
                                        visible: resRow.isChecked
                                        preferredRendererType: Shape.CurveRenderer
                                        ShapePath {
                                            strokeColor: Theme.accent.fg
                                            strokeWidth: 1.9
                                            fillColor: "transparent"
                                            capStyle: ShapePath.RoundCap
                                            joinStyle: ShapePath.RoundJoin
                                            PathSvg { path: "M3.5 7.8L6.2 10.6L11.6 4.4" }
                                        }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: resRow.removable
                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: sheet.toggleChecked(resRow.modelData)
                                    }
                                }

                                // Font filename
                                Label {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 39
                                    anchors.right: parent.right
                                    anchors.rightMargin: 35
                                    anchors.verticalCenter: parent.verticalCenter
                                    horizontalAlignment: Text.AlignLeft
                                    elide: Text.ElideRight
                                    text: resRow.modelData.name || resRow.modelData.family || ""
                                    textFormat: Text.PlainText
                                    font.pixelSize: 13
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(13, text)
                                    font.variableAxes: Theme.axesFor(13, sheet.dark)
                                    color: resRow.removable ? sheet.inkPrimary : sheet.inkDisabled
                                }

                                // Right-aligned 17×17 status badge
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 9.5
                                    y: 3.5
                                    width: 17
                                    height: 17
                                    radius: 8.5
                                    color: resRow.modelData.status === "pass" ? sheet.badgeGreen
                                         : resRow.modelData.status === "warning" ? sheet.badgeAmber
                                         : sheet.badgeRed
                                    Shape {
                                        visible: resRow.modelData.status === "pass"
                                        anchors.centerIn: parent
                                        width: 17
                                        height: 17
                                        preferredRendererType: Shape.CurveRenderer
                                        ShapePath {
                                            strokeColor: sheet.dark ? "#161616" : "#ffffff"
                                            strokeWidth: 1.75
                                            fillColor: "transparent"
                                            capStyle: ShapePath.RoundCap
                                            joinStyle: ShapePath.RoundJoin
                                            PathSvg { path: "M4.8 8.8L7.4 11.4L12.3 5.8" }
                                        }
                                    }
                                    Label {
                                        visible: resRow.modelData.status !== "pass"
                                        anchors.centerIn: parent
                                        text: resRow.modelData.status === "warning" ? "!" : "×"
                                        font.pixelSize: 11
                                        font.weight: 700
                                        color: sheet.dark ? "#161616" : "#ffffff"
                                    }
                                }
                            }

                            // Expandable detail lines
                            Column {
                                id: issueCol
                                visible: resRow.isExpanded
                                anchors.left: parent.left
                                anchors.leftMargin: 39
                                anchors.right: parent.right
                                anchors.rightMargin: 35
                                y: 24
                                spacing: 2
                                Repeater {
                                    model: resRow.issueList
                                    delegate: Label {
                                        required property string modelData
                                        width: issueCol.width
                                        horizontalAlignment: Text.AlignLeft
                                        wrapMode: Text.WordWrap
                                        text: modelData
                                        textFormat: Text.PlainText
                                        font.pixelSize: 11
                                        color: resRow.modelData.status === "pass"
                                            ? (sheet.dark ? "#9c9a98" : "#666666")
                                            : (resRow.modelData.status === "warning" ? sheet.badgeAmber : sheet.badgeRed)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Validation controls & summary below the list box (y=348..450)
        Item {
            visible: sheet.mode === "validate"
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 347.5
            width: 600
            height: 100

            // "Select all fonts" checkbox row
            Item {
                id: selectAllRow
                anchors.left: parent.left
                y: 0
                width: 160
                height: 16
                readonly property bool canSelect: sheet.removableResults.length > 0

                Rectangle {
                    anchors.left: parent.left
                    y: 0
                    width: 15
                    height: 15
                    radius: 4
                    color: sheet.allRemovableChecked ? Theme.accent.bg
                         : (selectAllRow.canSelect ? (sheet.dark ? "#464342" : "#e5e5e5") : sheet.checkDisabledFill)
                    Shape {
                        anchors.centerIn: parent
                        width: 15
                        height: 15
                        visible: sheet.allRemovableChecked
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: Theme.accent.fg
                            strokeWidth: 1.9
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M3.5 7.8L6.2 10.6L11.6 4.4" }
                        }
                    }
                }

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 19
                    y: 0.5
                    horizontalAlignment: Text.AlignLeft
                    text: qsTr("Select all fonts")
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, sheet.dark)
                    color: selectAllRow.canSelect ? sheet.inkPrimary : sheet.inkDisabled
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: selectAllRow.canSelect
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: sheet.toggleSelectAll()
                }
            }

            Label {
                anchors.left: parent.left
                y: 19.5
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Fonts installed either as part of the system or by system utilities cannot be selected for removal.")
                textFormat: Text.PlainText
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: Theme.axesFor(11, sheet.dark)
                color: sheet.inkPrimary
            }

            Label {
                anchors.left: parent.left
                y: 53.5
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                text: sheet.summaryHeadline
                textFormat: Text.PlainText
                font.pixelSize: 11
                font.weight: 400
                font.letterSpacing: Theme.trackingFor(11, text)
                font.variableAxes: Theme.axesFor(11, sheet.dark)
                color: sheet.inkPrimary
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 3
                y: 77
                spacing: 11.5
                Rectangle {
                    width: 11
                    height: 11
                    radius: 5.5
                    anchors.verticalCenter: parent.verticalCenter
                    color: Number(sheet.report?.errors ?? 0) > 0 ? sheet.badgeRed
                         : Number(sheet.report?.warnings ?? 0) > 0 ? sheet.badgeAmber
                         : sheet.badgeGreen
                    Shape {
                        visible: Number(sheet.report?.errors ?? 0) === 0 && Number(sheet.report?.warnings ?? 0) === 0
                        anchors.centerIn: parent
                        width: 11
                        height: 11
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: sheet.dark ? "#161616" : "#ffffff"
                            strokeWidth: 1.35
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: "M3.0 5.7L4.8 7.5L8.1 3.7" }
                        }
                    }
                    Label {
                        visible: Number(sheet.report?.errors ?? 0) > 0 || Number(sheet.report?.warnings ?? 0) > 0
                        anchors.centerIn: parent
                        text: Number(sheet.report?.errors ?? 0) > 0 ? "×" : "!"
                        font.pixelSize: 8
                        font.weight: 700
                        color: sheet.dark ? "#161616" : "#ffffff"
                    }
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: {
                        const parts = [];
                        if (Number(sheet.report?.passed ?? 0) > 0 || (Number(sheet.report?.warnings ?? 0) === 0 && Number(sheet.report?.errors ?? 0) === 0))
                            parts.push(sheet.passedSentence);
                        const w = Number(sheet.report?.warnings ?? 0);
                        const e = Number(sheet.report?.errors ?? 0);
                        if (w > 0) parts.push(w === 1 ? "1 font file had minor problems." : w + " font files had minor problems.");
                        if (e > 0) parts.push(e === 1 ? "1 font file had serious problems." : e + " font files had serious problems.");
                        return parts.join(" ");
                    }
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    font.weight: 400
                    font.letterSpacing: Theme.trackingFor(11, text)
                    font.variableAxes: Theme.axesFor(11, sheet.dark)
                    color: sheet.inkPrimary
                }
            }
        }

        // Duplicates list (mode === "duplicates") in the same 640×502 frame
        Rectangle {
            visible: sheet.mode === "duplicates"
            anchors.left: parent.left
            anchors.leftMargin: 19.5
            y: 72
            width: 600.5
            height: 356
            color: sheet.cardBg
            border.width: 1
            border.color: sheet.boxBorder
            clip: true

            Label {
                visible: (sheet.duplicates.groups || []).length === 0
                anchors.centerIn: parent
                text: qsTr("All installed fonts are unique. No duplicate copies were found.")
                textFormat: Text.PlainText
                font.pixelSize: 13
                color: sheet.dark ? "#909090" : "#777777"
            }

            Flickable {
                visible: (sheet.duplicates.groups || []).length > 0
                anchors.fill: parent
                anchors.margins: 10
                contentWidth: width
                contentHeight: dupCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: dupCol
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: sheet.duplicates.groups || []
                        delegate: Column {
                            required property var modelData
                            width: dupCol.width
                            spacing: 3
                            Label {
                                text: (modelData.family || qsTr("Unknown Font")) + (modelData.style ? (" — " + modelData.style) : "")
                                textFormat: Text.PlainText
                                font.pixelSize: 12
                                font.weight: 600
                                color: sheet.inkPrimary
                            }
                            Repeater {
                                model: modelData.copies || []
                                delegate: Row {
                                    required property var modelData
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    width: dupCol.width - 10
                                    spacing: 8
                                    Label {
                                        text: modelData.keep ? qsTr("Keep") : (modelData.user ? qsTr("Trash") : qsTr("System"))
                                        textFormat: Text.PlainText
                                        font.pixelSize: 11
                                        font.weight: 600
                                        color: modelData.keep ? sheet.badgeGreen : (modelData.user ? sheet.badgeAmber : "#8e8e93")
                                    }
                                    Label {
                                        width: parent.width - 60
                                        elide: Text.ElideMiddle
                                        text: modelData.file
                                        textFormat: Text.PlainText
                                        font.pixelSize: 11
                                        color: sheet.dark ? "#b0aeac" : "#555555"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Bottom footer: circular '?' help button (left) + Remove Checked / Done (right)
        Rectangle {
            id: helpBtn
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 458
            width: 24
            height: 24
            radius: 12
            color: helpTap.pressed ? (sheet.dark ? "#4a4846" : "#dfdfdf") : (sheet.dark ? "#383735" : "#efefef")
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Font Validation Help")
            Keys.onSpacePressed: sheet.helpOpen = !sheet.helpOpen
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheet.helpOpen = !sheet.helpOpen; }
            Label {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "?"
                textFormat: Text.PlainText
                font.pixelSize: 14
                font.weight: 400
                color: sheet.dark ? "#e3e3e3" : "#282828"
            }
            MouseArea {
                id: helpTap
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: sheet.helpOpen = !sheet.helpOpen
            }
        }

        // Inline help popover above '?' button
        Rectangle {
            visible: sheet.helpOpen
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 382
            width: 340
            height: helpText.implicitHeight + 18
            radius: 8
            color: sheet.dark ? "#363433" : "#ffffff"
            border.width: 1
            border.color: sheet.boxBorder
            z: 20
            Label {
                id: helpText
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                y: 9
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                text: qsTr("Green check: font passed validation. Yellow warning: minor problems found. Red error: serious problems found; user-installed fonts can be checked and removed.")
                textFormat: Text.PlainText
                font.pixelSize: 11
                color: sheet.inkPrimary
            }
        }

        // Validation mode: Remove Checked (x=490.5, y=458, 129.5×24)
        Rectangle {
            id: removeBtn
            visible: sheet.mode === "validate"
            readonly property bool canRemove: sheet.checkedFiles.length > 0
            anchors.left: parent.left
            anchors.leftMargin: 490.5
            y: 458
            width: 129.5
            height: 24
            radius: 6
            color: canRemove
                ? (remTap.pressed ? Theme.accent.pressed : Theme.accent.bg)
                : (sheet.dark ? "#2f2c2b" : "#f6f6f6")
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.dark ? "#8e8c8a" : "#707070"
            activeFocusOnTab: canRemove
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Remove Checked")
            Keys.onSpacePressed: if (canRemove) sheet.removeChecked()
            Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } if (canRemove) sheet.removeChecked(); }
            Label {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Remove Checked")
                textFormat: Text.PlainText
                font.pixelSize: 13
                font.weight: removeBtn.canRemove ? 600 : 400
                font.letterSpacing: Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, sheet.dark)
                color: removeBtn.canRemove ? Theme.accent.fg : (sheet.dark ? "#747170" : "#b8b8b8")
            }
            MouseArea {
                id: remTap
                anchors.fill: parent
                enabled: removeBtn.canRemove
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: sheet.removeChecked()
            }
        }

        // Duplicates mode: Resolve Automatically + Done
        Row {
            visible: sheet.mode === "duplicates"
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 458
            spacing: 8
            PushButton {
                visible: (sheet.duplicates.removable || []).length > 0
                width: 156; height: 24
                text: qsTr("Resolve Automatically")
                primary: true
                onClicked: {
                    const files = sheet.duplicates.removable.slice();
                    sheet.dismiss();
                    sheet.resolveRequested(files);
                }
            }
            PushButton {
                width: 76; height: 24
                text: qsTr("Done")
                primary: (sheet.duplicates.removable || []).length === 0
                onSheet: (sheet.duplicates.removable || []).length > 0
                onClicked: sheet.dismiss()
            }
        }
    }

    FocusTrap {
        target: card
        active: sheet.visible
    }
}

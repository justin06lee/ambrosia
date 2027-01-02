import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Image ▸ Adjust Date and Time…, pixel-matched to macOS 27.3 Photos'
// IPXAdjustAssetsDateTimeViewController.nib (611×582 pt modal sheet).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 611
    implicitHeight: 582
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showPreview: !matchNib
    property bool showMap: !matchNib
    property alias cardItem: card

    property string photoTitle: "<title>"
    property string photoSource: ""
    property string originalDateText: "2/13/1982,    1:00:00 AM"
    property string adjustedDateText: "2/13/1982,    1:00:00 AM"
    property string deltaText: qsTr("The original photos will not be adjusted.")
    property string timeZoneText: matchNib ? "Button" : "UTC+09:00 — Asia/Seoul"
    property string closestCity: ""
    onClosestCityChanged: if (cityInput.text !== closestCity) cityInput.text = closestCity
    property int selectedBand: 21 // UTC+9 default
    property bool cityMenuOpen: false

    readonly property var cities: [
        { city: "Honolulu, USA", zone: "UTC-10:00 — Pacific/Honolulu", band: 2 },
        { city: "Anchorage, USA", zone: "UTC-09:00 — America/Anchorage", band: 3 },
        { city: "Cupertino, USA", zone: "UTC-08:00 — America/Los_Angeles", band: 4 },
        { city: "Denver, USA", zone: "UTC-07:00 — America/Denver", band: 5 },
        { city: "Chicago, USA", zone: "UTC-06:00 — America/Chicago", band: 6 },
        { city: "New York, USA", zone: "UTC-05:00 — America/New_York", band: 7 },
        { city: "São Paulo, Brazil", zone: "UTC-03:00 — America/Sao_Paulo", band: 9 },
        { city: "London, UK", zone: "UTC+00:00 — Europe/London", band: 12 },
        { city: "Paris, France", zone: "UTC+01:00 — Europe/Paris", band: 13 },
        { city: "Cairo, Egypt", zone: "UTC+02:00 — Africa/Cairo", band: 14 },
        { city: "Dubai, UAE", zone: "UTC+04:00 — Asia/Dubai", band: 16 },
        { city: "Mumbai, India", zone: "UTC+05:30 — Asia/Kolkata", band: 17 },
        { city: "Bangkok, Thailand", zone: "UTC+07:00 — Asia/Bangkok", band: 19 },
        { city: "Singapore", zone: "UTC+08:00 — Asia/Singapore", band: 20 },
        { city: "Seoul, South Korea", zone: "UTC+09:00 — Asia/Seoul", band: 21 },
        { city: "Tokyo, Japan", zone: "UTC+09:00 — Asia/Tokyo", band: 21 },
        { city: "Sydney, Australia", zone: "UTC+10:00 — Australia/Sydney", band: 22 }
    ]

    signal adjusted(string newDateText, string zone, string city)
    signal dateTimeAdjusted(double deltaMs, string zone, string city)
    property double originalMs: 0
    property double adjustedMs: 0

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color dpFill: dark ? "#171717" : "#ffffff"
    readonly property color dpRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#2e2c2c" : "#ebebeb")
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: (Theme.increaseContrast || Theme.showBorders)
        ? (dark ? "#8e8c8a" : "#707070")
        : (dark ? "#3f3e3e" : "#e0e0e0")
    readonly property color comboBtnFill: dark ? "#2b2b2b" : "#e8e8e8"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dark ? "#4a4949" : "#dfdfdf"
    readonly property color primaryFill: activeControls ? (dark ? "#0d7eff" : "#0078fb") : ctrlFill
    readonly property color primaryInk: activeControls ? "#ffffff" : btnInk
    readonly property color headingInk: dark ? "#fbfbfb" : "#050505"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    function formatDeltaText(diffMin) {
        const absMin = Math.abs(Math.round(diffMin));
        if (absMin === 0)
            return qsTr("The original photos will not be adjusted.");
        const days = Math.floor(absMin / 1440);
        const hrs = Math.floor((absMin % 1440) / 60);
        const mins = absMin % 60;
        const parts = [];
        if (days > 0) parts.push(days === 1 ? qsTr("%1 day").arg(days) : qsTr("%1 days").arg(days));
        if (hrs > 0) parts.push(hrs === 1 ? qsTr("%1 hour").arg(hrs) : qsTr("%1 hours").arg(hrs));
        if (mins > 0 || parts.length === 0) parts.push(mins === 1 ? qsTr("%1 minute").arg(mins) : qsTr("%1 minutes").arg(mins));
        return qsTr("The original photos will be adjusted by %1.").arg(parts.join(" "));
    }

    function formatLocaleDateTime(ms) {
        const d = new Date(ms);
        if (!Number.isFinite(d.getTime()))
            return "";
        const loc = Qt.locale();
        const name = String(loc.name || "");
        if (/^ko(?:$|[_-])/i.test(name))
            return loc.toString(d, "yyyy년 M월 d일 AP h:mm:ss");
        if (/^ar(?:$|[_-])/i.test(name))
            return loc.toString(d, "d MMM yyyy، h:mm:ss\u202FAP");
        return loc.toString(d, "M/d/yyyy, h:mm:ss\u202FAP");
    }

    function open(title, sourceUrl, dateStr, takenMs) {
        photoTitle = title && title.length > 0 ? title : qsTr("Selected Photo");
        photoSource = sourceUrl || "";
        const baseMs = (typeof takenMs === "number" && Number.isFinite(takenMs) && takenMs > 0)
            ? takenMs
            : (dateStr && dateStr.length > 0 && Number.isFinite(Date.parse(dateStr)) ? Date.parse(dateStr) : Date.now());
        originalMs = baseMs;
        adjustedMs = baseMs;
        const d = dateStr && dateStr.length > 0 ? dateStr : formatLocaleDateTime(baseMs);
        originalDateText = d;
        adjustedDateText = d;
        deltaText = qsTr("The original photos will not be adjusted.");
        closestCity = "Seoul, South Korea";
        timeZoneText = "UTC+09:00 — Asia/Seoul";
        selectedBand = 21;
        cityMenuOpen = false;
        visible = true;
    }

    function dismiss() {
        cityMenuOpen = false;
        visible = false;
    }

    function submitAdjust() {
        const formattedCur = (Number.isFinite(sheet.adjustedMs) && sheet.adjustedMs > 0)
            ? formatLocaleDateTime(sheet.adjustedMs) : "";
        const parsed = (sheet.adjustedDateText !== formattedCur) ? Date.parse(sheet.adjustedDateText) : NaN;
        const finalMs = Number.isFinite(parsed) ? parsed : sheet.adjustedMs;
        const deltaMs = (Number.isFinite(finalMs) && Number.isFinite(sheet.originalMs))
            ? (finalMs - sheet.originalMs) : 0;
        sheet.adjusted(sheet.adjustedDateText, sheet.timeZoneText, sheet.closestCity);
        sheet.dateTimeAdjusted(deltaMs, sheet.timeZoneText, sheet.closestCity);
        sheet.dismiss();
    }

    function stepMinutes(delta) {
        const formattedCur = (Number.isFinite(sheet.adjustedMs) && sheet.adjustedMs > 0)
            ? formatLocaleDateTime(sheet.adjustedMs) : "";
        const parsed = (sheet.adjustedDateText !== formattedCur) ? Date.parse(sheet.adjustedDateText) : NaN;
        const base = Number.isFinite(parsed) ? parsed : (Number.isFinite(sheet.adjustedMs) && sheet.adjustedMs > 0 ? sheet.adjustedMs : Date.now());
        const nextMs = base + delta * 60000;
        if (!Number.isFinite(nextMs))
            return;
        sheet.adjustedMs = nextMs;
        sheet.adjustedDateText = formatLocaleDateTime(nextMs);
        const origMs = (Number.isFinite(sheet.originalMs) && sheet.originalMs > 0) ? sheet.originalMs : Date.parse(sheet.originalDateText);
        if (Number.isFinite(origMs)) {
            sheet.deltaText = formatDeltaText((nextMs - origMs) / 60000);
        } else {
            sheet.deltaText = qsTr("The original photos will be adjusted to the new date and time.");
        }
    }

    anchors.fill: parent
    visible: false
    z: 45

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: Theme.dark ? "#40000000" : "#26000000"
    }
    MouseArea {
        anchors.fill: parent
        visible: !sheet.matchNib
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 611
        height: 582
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.cityMenuOpen = false
        }

        // Top-left photo thumbnail preview (x=16, y=16, 228×170)
        Rectangle {
            visible: sheet.showPreview
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 16; width: 228; height: 170; radius: 6
            color: Theme.dark ? "#141414" : "#f0f0f0"
            border.width: 1; border.color: Theme.dark ? "#303030" : "#dcdcdc"
            clip: true
            Image {
                anchors.fill: parent
                source: sheet.photoSource
                sourceSize: Qt.size(456, 340)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        // Heading & photo title
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 258
            y: 16.5; width: 341
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Adjust date and time of selected photos")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 258
            y: 48.5; width: 341; elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
            text: sheet.photoTitle
            textFormat: Text.PlainText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Original date row
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 248
            y: 78.5; width: 66.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Original:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 334
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 78.5
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
            text: sheet.originalDateText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 }); font.features: ({ "tnum": 1 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        // Adjusted date row + DatePicker + Stepper
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 248
            y: 100; width: 66.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Adjusted:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 322.5
            y: 99.5; width: sheet.matchNib ? 165 : 236; height: 26; radius: 7
            color: sheet.dpFill
            border.width: 1
            border.color: adjInput.activeFocus ? "#017aff" : sheet.dpRim
            TextInput {
                id: adjInput
                anchors.fill: parent; anchors.leftMargin: 10.5; anchors.rightMargin: sheet.matchNib ? 1 : 8; anchors.topMargin: 1
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.adjustedDateText
                onTextEdited: {
                    sheet.adjustedDateText = text;
                    const parsed = Date.parse(text);
                    if (Number.isFinite(parsed)) {
                        sheet.adjustedMs = parsed;
                        sheet.deltaText = Number.isFinite(sheet.originalMs) && sheet.originalMs > 0
                            ? sheet.formatDeltaText((parsed - sheet.originalMs) / 60000)
                            : qsTr("The original photos will be adjusted to the new date and time.");
                    } else {
                        sheet.deltaText = text === sheet.originalDateText
                            ? qsTr("The original photos will not be adjusted.")
                            : qsTr("The original photos will be adjusted to the new date and time.");
                    }
                }
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 }); font.features: ({ "tnum": 1 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submitAdjust(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submitAdjust(); }
                Keys.onUpPressed: sheet.stepMinutes(1)
                Keys.onDownPressed: sheet.stepMinutes(-1)
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            adjInput.forceActiveFocus();
                            adjCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: adjCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: adjInput.canUndo; onTriggered: { adjInput.undo(); sheet.adjustedDateText = adjInput.text; } }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: adjInput.canRedo; onTriggered: { adjInput.redo(); sheet.adjustedDateText = adjInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: adjInput.selectedText.length > 0; onTriggered: { adjInput.cut(); sheet.adjustedDateText = adjInput.text; } }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: adjInput.selectedText.length > 0; onTriggered: adjInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: adjInput.canPaste; onTriggered: { adjInput.paste(); sheet.adjustedDateText = adjInput.text; } }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: adjInput.text.length > 0; onTriggered: adjInput.selectAll() }
                }
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: sheet.matchNib ? 490.5 : 561.5
            y: 100.5; width: 19.5; height: 24; radius: 6
            color: sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.right: parent.right
                anchors.rightMargin: 3
                y: 11.5; height: 1
                color: sheet.dark ? "#555353" : "#cbcbcb"
            }
            Canvas {
                anchors.fill: parent
                property color ink: sheet.labelInk
                onInkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = ink;
                    ctx.lineWidth = 1.6;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(6.8, 9.2); ctx.lineTo(9.75, 5.8); ctx.lineTo(12.7, 9.2);
                    ctx.moveTo(6.8, 14.8); ctx.lineTo(9.75, 18.2); ctx.lineTo(12.7, 14.8);
                    ctx.stroke();
                }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: (mouse) => sheet.stepMinutes(mouse.y < height / 2 ? 1 : -1)
            }
        }

        // Delta caption
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 323.5
            y: 141; width: 270
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignLeft
            text: sheet.deltaText
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }

        // Interactive world time zone band map (x=16, y=220, 578×244)
        Rectangle {
            visible: sheet.showMap
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 220; width: 578; height: 244; radius: 8
            color: Theme.dark ? "#132234" : "#cfe3f6"
            border.width: 1; border.color: Theme.dark ? "#2c3c4f" : "#b5cde4"
            clip: true

            Row {
                LayoutMirroring.enabled: false
                LayoutMirroring.childrenInherit: true
                anchors.fill: parent
                Repeater {
                    model: 24
                    delegate: Rectangle {
                        required property int index
                        width: parent.width / 24
                        height: parent.height
                        color: index === sheet.selectedBand
                            ? (Theme.dark ? "#55017aff" : "#44017aff")
                            : (index % 2 === 0 ? "transparent" : (Theme.dark ? "#12ffffff" : "#10000000"))
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                sheet.selectedBand = index;
                                const match = sheet.cities.find(c => c.band === index);
                                if (match) {
                                    sheet.closestCity = match.city;
                                    sheet.timeZoneText = match.zone;
                                } else {
                                    const off = index - 12;
                                    sheet.timeZoneText = "UTC" + (off >= 0 ? "+" : "") + off + ":00";
                                }
                            }
                        }
                    }
                }
            }
        }

        // Time Zone row
        Text {
            anchors.left: parent.left
            anchors.leftMargin: sheet.matchNib ? 132 : 92
            y: 473.5; width: sheet.matchNib ? 84.5 : 124.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Time Zone:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 225
            y: 473.5; width: 245; elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
            text: sheet.timeZoneText
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.labelInk
            renderType: Text.NativeRendering
        }

        // Closest City row + ComboBox
        Text {
            anchors.left: parent.left
            anchors.leftMargin: sheet.matchNib ? 132 : 92
            y: 493.5; width: sheet.matchNib ? 84.5 : 124.5; height: 26
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: qsTr("Closest City:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: sheet.headingInk
            renderType: Text.NativeRendering
        }
        Rectangle {
            id: cityCombo
            anchors.left: parent.left
            anchors.leftMargin: 224
            y: 493; width: 247; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: cityInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: cityInput
                anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 32
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.closestCity
                onTextChanged: sheet.closestCity = text
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                color: sheet.headingInk
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.headingInk
                selectByMouse: true
                clip: true
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submitAdjust(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submitAdjust(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            cityInput.forceActiveFocus();
                            cityCtxMenu.open();
                        }
                    }
                }
                Platform.Menu {
                    id: cityCtxMenu
                    onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
                    onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
                    Platform.MenuItem { text: qsTr("Undo"); enabled: cityInput.canUndo; onTriggered: cityInput.undo() }
                    Platform.MenuItem { text: qsTr("Redo"); enabled: cityInput.canRedo; onTriggered: cityInput.redo() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Cut"); enabled: cityInput.selectedText.length > 0; onTriggered: cityInput.cut() }
                    Platform.MenuItem { text: qsTr("Copy"); enabled: cityInput.selectedText.length > 0; onTriggered: cityInput.copy() }
                    Platform.MenuItem { text: qsTr("Paste"); enabled: cityInput.canPaste; onTriggered: cityInput.paste() }
                    Platform.MenuSeparator {}
                    Platform.MenuItem { text: qsTr("Select All"); enabled: cityInput.text.length > 0; onTriggered: cityInput.selectAll() }
                }
            }

            Rectangle {
                anchors.right: parent.right; anchors.rightMargin: 4; y: 4; width: 23.5; height: 18; radius: 4.5
                color: sheet.comboBtnFill
                Canvas {
                    anchors.fill: parent
                    property color ink: sheet.labelInk
                    onInkChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = ink;
                        ctx.lineWidth = 1.45;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(8.3, 7.2);
                        ctx.lineTo(11.75, 10.8);
                        ctx.lineTo(15.2, 7.2);
                        ctx.stroke();
                    }
                }
                MouseArea { anchors.fill: parent; onClicked: sheet.cityMenuOpen = !sheet.cityMenuOpen }
            }
        }

        // Bottom buttons: Revert, Cancel, Adjust
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 20
            y: 538; width: 63.5; height: 24; radius: 7
            color: revMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Revert")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: revMa; anchors.fill: parent
                onClicked: {
                    sheet.adjustedMs = sheet.originalMs;
                    sheet.adjustedDateText = sheet.originalDateText;
                    sheet.deltaText = qsTr("The original photos will not be adjusted.");
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 443
            y: 538; width: 68; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.ctrlPressed : sheet.ctrlFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.btnInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 523
            y: 538; width: 68; height: 24; radius: 7
            color: adjMa.pressed
                ? (sheet.activeControls ? "#0066d6" : sheet.ctrlPressed)
                : sheet.primaryFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: sheet.fieldRim
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Adjust")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: sheet.activeControls ? Font.Medium : Font.Normal
                font.variableAxes: ({ opsz: 13 })
                color: sheet.primaryInk
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: adjMa; anchors.fill: parent
                onClicked: sheet.submitAdjust()
            }
        }

        // City dropdown popup
        Rectangle {
            visible: sheet.cityMenuOpen
            anchors.left: cityCombo.left
            y: cityCombo.y - 184
            width: cityCombo.width; height: 180; radius: 8; z: 25
            color: Theme.dark ? "#2a2a2a" : "#ffffff"
            border.width: 1; border.color: Theme.dark ? "#444444" : "#d8d8d8"
            Flickable {
                anchors.fill: parent; anchors.margins: 4
                contentWidth: width; contentHeight: cityCol.implicitHeight
                clip: true
                Column {
                    id: cityCol; width: parent.width
                    Repeater {
                        model: sheet.cities
                        delegate: Rectangle {
                            required property var modelData
                            width: cityCol.width; height: 22; radius: 4
                            color: cMa.containsMouse ? "#017aff" : "transparent"
                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignLeft
                                elide: Text.ElideRight
                                text: modelData.city
                                font.family: Theme.uiFont; font.pixelSize: 12
                                color: cMa.containsMouse ? "#ffffff" : sheet.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                id: cMa; anchors.fill: parent; hoverEnabled: true
                                onClicked: {
                                    sheet.closestCity = modelData.city;
                                    sheet.timeZoneText = modelData.zone;
                                    sheet.selectedBand = modelData.band;
                                    sheet.cityMenuOpen = false;
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; }
        if (sheet.cityMenuOpen) sheet.cityMenuOpen = false;
        else sheet.dismiss();
    }
    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.cityMenuOpen
        target: card
    }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: { if (sheet.cityMenuOpen) sheet.cityMenuOpen = false; else sheet.dismiss(); }
    }

}

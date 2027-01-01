import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// View ▸ Time Zone…, pixel-matched to macOS 27.3 Calendar's
// TimeZonePickerSheet.nib (692×423 pt sheet: bold heading, instruction subtitle,
// interactive world time-zone band map, Time zone readout, Closest city
// combo box with searchable city dropdown, progress spinner, Cancel / OK).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: true
    property bool matchNib: false
    property bool showMap: true
    property bool showSpinner: false
    property alias cardItem: card
    implicitWidth: 692
    implicitHeight: 423
    property string zoneLabel: "Korea Standard Time (UTC+9)"
    property string cityText: "Seoul, South Korea"
    property bool cityMenuOpen: false
    signal chosen(string zone, string city)

    readonly property var cities: [
        { city: "Honolulu, United States", zone: "Hawaii-Aleutian Standard Time (UTC-10)", utc: -10, lat: 21.3, lon: -157.8 },
        { city: "Anchorage, United States", zone: "Alaska Standard Time (UTC-9)", utc: -9, lat: 61.2, lon: -149.9 },
        { city: "Los Angeles, United States", zone: "Pacific Standard Time (UTC-8)", utc: -8, lat: 34.1, lon: -118.2 },
        { city: "San Francisco, United States", zone: "Pacific Standard Time (UTC-8)", utc: -8, lat: 37.8, lon: -122.4 },
        { city: "Denver, United States", zone: "Mountain Standard Time (UTC-7)", utc: -7, lat: 39.7, lon: -105.0 },
        { city: "Chicago, United States", zone: "Central Standard Time (UTC-6)", utc: -6, lat: 41.9, lon: -87.6 },
        { city: "New York, United States", zone: "Eastern Standard Time (UTC-5)", utc: -5, lat: 40.7, lon: -74.0 },
        { city: "Toronto, Canada", zone: "Eastern Standard Time (UTC-5)", utc: -5, lat: 43.7, lon: -79.4 },
        { city: "São Paulo, Brazil", zone: "Brasilia Standard Time (UTC-3)", utc: -3, lat: -23.5, lon: -46.6 },
        { city: "London, United Kingdom", zone: "Greenwich Mean Time (UTC+0)", utc: 0, lat: 51.5, lon: -0.1 },
        { city: "Paris, France", zone: "Central European Time (UTC+1)", utc: 1, lat: 48.9, lon: 2.3 },
        { city: "Berlin, Germany", zone: "Central European Time (UTC+1)", utc: 1, lat: 52.5, lon: 13.4 },
        { city: "Cairo, Egypt", zone: "Eastern European Time (UTC+2)", utc: 2, lat: 30.0, lon: 31.2 },
        { city: "Dubai, United Arab Emirates", zone: "Gulf Standard Time (UTC+4)", utc: 4, lat: 25.2, lon: 55.3 },
        { city: "Mumbai, India", zone: "India Standard Time (UTC+5:30)", utc: 5.5, lat: 19.1, lon: 72.9 },
        { city: "Bangkok, Thailand", zone: "Indochina Time (UTC+7)", utc: 7, lat: 13.8, lon: 100.5 },
        { city: "Singapore, Singapore", zone: "Singapore Standard Time (UTC+8)", utc: 8, lat: 1.3, lon: 103.8 },
        { city: "Seoul, South Korea", zone: "Korea Standard Time (UTC+9)", utc: 9, lat: 37.6, lon: 127.0 },
        { city: "Tokyo, Japan", zone: "Japan Standard Time (UTC+9)", utc: 9, lat: 35.7, lon: 139.7 },
        { city: "Sydney, Australia", zone: "Australian Eastern Time (UTC+10)", utc: 10, lat: -33.9, lon: 151.2 },
        { city: "Auckland, New Zealand", zone: "New Zealand Standard Time (UTC+12)", utc: 12, lat: -36.8, lon: 174.8 }
    ]

    property var selectedCityObj: cities[17]

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color innerBtnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnFace: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: activeControls ? "#017aff" : btnFace
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#262626"

    function open(curZone, curCity) {
        const match = cities.find(c => c.city === curCity || c.zone === curZone) || cities[17];
        selectedCityObj = match;
        zoneLabel = curZone || match.zone;
        cityText = curCity || match.city;
        cityInput.text = cityText;
        cityMenuOpen = false;
        visible = true;
    }

    function pickCity(obj) {
        selectedCityObj = obj;
        zoneLabel = obj.zone;
        cityText = obj.city;
        cityInput.text = obj.city;
        cityMenuOpen = false;
        mapCanvas.requestPaint();
    }

    function pickByMapX(mx, mapW) {
        const lon = (mx / mapW) * 360.0 - 180.0;
        let best = cities[0];
        let bestDist = 1e9;
        for (let i = 0; i < cities.length; i++) {
            const d = Math.abs(cities[i].lon - lon);
            if (d < bestDist) {
                bestDist = d;
                best = cities[i];
            }
        }
        pickCity(best);
    }

    function dismiss() {
        cityMenuOpen = false;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
    }

    function submit() {
        const z = zoneLabel;
        const c = cityInput.text.trim() || cityText;
        cityMenuOpen = false;
        visible = false;
        if (window && window.takeKeys)
            window.takeKeys();
        chosen(z, c);
    }

    anchors.fill: parent
    visible: false
    z: 45

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: {
            if (sheet.cityMenuOpen) sheet.cityMenuOpen = false;
            else sheet.dismiss();
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#40000000" : "#26000000"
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
        width: 692
        height: 423
        radius: sheet.matchNib ? 0 : 16
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.increaseContrast
            ? (sheet.dark ? "#8e8d8b" : "#5c5b5a")
            : Theme.showBorders
                ? (sheet.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                : (sheet.dark ? "#3a3a3a" : "#e0e0e0")
        layer.enabled: !sheet.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: sheet.dark ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: sheet.cityMenuOpen = false
        }

        // Bold heading (x=20, y=17.5, 13 pt Bold)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 17.5; width: 652
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Select a new time zone.")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 700
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Instruction subtitle (x=20, y=41.5, 11 pt Regular)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 41.5; width: 652
            horizontalAlignment: Text.AlignLeft
            text: qsTr("Click your part of the world, and then choose a city from the pop-up menu.")
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: 400
            font.variableAxes: ({ opsz: 11 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }

        // Interactive world time-zone band map (x=20, y=67, w=652, h=242)
        Rectangle {
            visible: sheet.showMap
            anchors.left: parent.left; anchors.leftMargin: 20; y: 67; width: 652; height: 242; radius: 8
            color: sheet.dark ? "#16202a" : "#dfeaf4"
            border.width: 1
            border.color: sheet.dark ? "#333333" : "#d0d8e0"
            clip: true

            Canvas {
                id: mapCanvas
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.clearRect(0, 0, width, height);
                    const dark = sheet.dark;
                    // 24 UTC vertical bands
                    const bandW = width / 24.0;
                    for (let i = 0; i < 24; i++) {
                        if (i % 2 === 1) {
                            ctx.fillStyle = dark ? "rgba(255,255,255,0.03)" : "rgba(0,0,0,0.025)";
                            ctx.fillRect(i * bandW, 0, bandW, height);
                        }
                    }
                    // Highlight selected UTC band
                    if (sheet.selectedCityObj) {
                        const bx = ((sheet.selectedCityObj.utc + 12) / 24.0) * width;
                        ctx.fillStyle = "rgba(1, 122, 255, 0.22)";
                        ctx.fillRect(bx - bandW * 0.5, 0, bandW, height);
                    }
                    // Stylized landmasses
                    ctx.fillStyle = dark ? "#2e463a" : "#9dc3a4";
                    const blobs = [
                        [45, 32, 130, 82],   // North America
                        [142, 128, 62, 86],  // South America
                        [262, 34, 72, 54],   // Europe
                        [266, 94, 82, 94],   // Africa
                        [340, 32, 175, 92],  // Asia
                        [468, 152, 74, 54]   // Australia
                    ];
                    for (let i = 0; i < blobs.length; i++) {
                        const b = blobs[i];
                        ctx.beginPath();
                        ctx.roundedRect(b[0], b[1], b[2], b[3], 14, 14);
                        ctx.fill();
                    }
                    // City pin
                    if (sheet.selectedCityObj) {
                        const px = ((sheet.selectedCityObj.lon + 180.0) / 360.0) * width;
                        const py = ((90.0 - sheet.selectedCityObj.lat) / 180.0) * height;
                        ctx.fillStyle = "#017aff";
                        ctx.beginPath();
                        ctx.arc(px, py, 5, 0, Math.PI * 2);
                        ctx.fill();
                        ctx.strokeStyle = "#ffffff";
                        ctx.lineWidth = 1.6;
                        ctx.stroke();
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: (m) => sheet.pickByMapX(m.x, parent.width)
            }
        }

        // "Time zone:" label + readout
        Text {
            anchors.left: parent.left; anchors.leftMargin: 132.5; y: 316.5; width: 79.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Time zone:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 221; y: 316.5; width: 340
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheet.zoneLabel
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.bodyInk
            renderType: Text.NativeRendering
        }

        // "Closest city:" label + combo box (x=219.5, y=335, w=240, h=26, r=7.5)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 132.5; y: 340.5; width: 79.5
            horizontalAlignment: Text.AlignRight
            text: qsTr("Closest city:")
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
            font.variableAxes: ({ opsz: 13 })
            color: sheet.ink
            renderType: Text.NativeRendering
        }
        Rectangle {
            id: comboBox
            anchors.left: parent.left; anchors.leftMargin: 219.5; y: 335; width: 240; height: 26; radius: 7.5
            color: sheet.fieldFill
            border.width: 1
            border.color: cityInput.activeFocus ? "#017aff" : sheet.fieldRim

            TextInput {
                id: cityInput
                anchors.left: parent.left
                anchors.right: comboDropBtn.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: 1
                anchors.leftMargin: 7
                anchors.rightMargin: 4
                horizontalAlignment: TextInput.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: sheet.cityText
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                color: sheet.ink
                renderType: Text.NativeRendering
                selectionColor: Theme.textHighlight; selectedTextColor: sheet.ink
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.submit(); }
                Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheet.dismiss(); }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: (mouse) => { mouse.accepted = true; tzCityMenu.open(); }
                }
                Platform.Menu {
                    id: tzCityMenu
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

            // Inner right dropdown button (x=431..454.5 -> local x=211.5, y=4, w=23.5, h=18, r=4.5)
            Rectangle {
                id: comboDropBtn
                anchors.right: parent.right; anchors.rightMargin: 5; y: 4; width: 23.5; height: 18; radius: 4.5
                color: dropMa.pressed ? sheet.btnPressed : sheet.innerBtnFill

                Canvas {
                    anchors.centerIn: parent
                    width: 10; height: 8
                    property color inkColor: sheet.bodyInk
                    onInkColorChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        if (!ctx) return;
                        ctx.clearRect(0, 0, width, height);
                        ctx.strokeStyle = inkColor;
                        ctx.lineWidth = 1.45;
                        ctx.lineCap = "round";
                        ctx.lineJoin = "round";
                        ctx.beginPath();
                        ctx.moveTo(1.8, 2.2);
                        ctx.lineTo(5.0, 5.8);
                        ctx.lineTo(8.2, 2.2);
                        ctx.stroke();
                    }
                }

                MouseArea {
                    id: dropMa
                    anchors.fill: parent
                    onClicked: sheet.cityMenuOpen = !sheet.cityMenuOpen
                }
            }
        }

        // 8-spoke progress spinner (x=467, y=340, 16×16)
        Canvas {
            visible: sheet.showSpinner
            anchors.left: parent.left; anchors.leftMargin: 467; y: 340; width: 16; height: 16
            property bool darkMode: sheet.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                const cx = 8, cy = 8;
                ctx.lineWidth = 1.5;
                ctx.lineCap = "round";
                for (let i = 0; i < 8; i++) {
                    const a = (i * Math.PI) / 4.0 - Math.PI / 2.0;
                    const t = ((8 - i) % 8) / 7.0;
                    const alpha = 0.25 + (1.0 - t) * 0.55;
                    ctx.strokeStyle = darkMode
                        ? ("rgba(210,210,210," + alpha.toFixed(2) + ")")
                        : ("rgba(90,90,90," + alpha.toFixed(2) + ")");
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * 3.5, cy + Math.sin(a) * 3.5);
                    ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8);
                    ctx.stroke();
                }
            }
        }

        // City dropdown popup
        Rectangle {
            visible: sheet.cityMenuOpen
            z: 35
            anchors.left: comboBox.left; y: 173; width: 240; height: 162; radius: 7
            color: sheet.dark ? "#2b2b2b" : "#f8f8f8"
            border.width: 1; border.color: sheet.dark ? "#464646" : "#d8d8d8"
            clip: true

            ListView {
                anchors.fill: parent; anchors.margins: 4; clip: true
                model: sheet.cities
                delegate: Rectangle {
                    required property var modelData
                    width: parent ? parent.width : 232; height: 22; radius: 4
                    color: cMa.containsMouse ? "#017aff" : "transparent"
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 10
                        anchors.right: parent.right; anchors.rightMargin: 6
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.city
                        font.family: Theme.uiFont; font.pixelSize: 12
                        color: cMa.containsMouse ? "#ffffff" : sheet.bodyInk
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: cMa; anchors.fill: parent; hoverEnabled: true
                        onClicked: sheet.pickCity(modelData)
                    }
                }
            }
        }

        // Cancel button (x=444, y=380, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 444; y: 380; width: 72; height: 24; radius: 7
            color: cancelMa.pressed ? sheet.btnPressed : sheet.btnFace
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("Cancel")
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: cancelMa; anchors.fill: parent; onClicked: sheet.dismiss() }
        }

        // OK button (x=528, y=380, w=72, h=24, r=7)
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 528; y: 380; width: 72; height: 24; radius: 7
            color: !sheet.activeControls ? sheet.btnFace
                : okMa.pressed ? "#0066d6" : sheet.primaryFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: qsTr("OK")
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: sheet.activeControls ? 500 : 400
                font.variableAxes: ({ opsz: 13 })
                color: sheet.activeControls ? "#ffffff" : sheet.bodyInk
                renderType: Text.NativeRendering
            }
            MouseArea { id: okMa; anchors.fill: parent; onClicked: sheet.submit() }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        paused: sheet.cityMenuOpen
        target: card
    }
}

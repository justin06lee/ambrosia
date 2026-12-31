import QtQuick
import Ambrosia

// System Password Assistant pane, pixel-matched to macOS 27.3 Golden Gate
// SecurityInterface.framework SFPasswordAsstView.nib (348×227 pt).
Rectangle {
    id: root

    implicitWidth: 348
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool matchNib: false
    property bool hostedInSheet: false
    color: root.dark ? "#242222" : "#ffffff"

    onDarkChanged: {
        popChev.requestPaint()
        comboChev.requestPaint()
        entropyBar.requestPaint()
    }

    readonly property var passwordTypes: ["Random", "Memorable", "Letters & Numbers", "Numbers Only"]
    function typeLabel(t) {
        if (t === "Random") return qsTr("Random");
        if (t === "Memorable") return qsTr("Memorable");
        if (t === "Letters & Numbers") return qsTr("Letters & Numbers");
        if (t === "Numbers Only") return qsTr("Numbers Only");
        if (t === "Manual") return qsTr("Manual");
        return t;
    }
    property string passwordType: matchNib ? "Manual" : "Random"
    property string suggestion: ""
    property int passwordLength: 12
    // Generator-supplied real Shannon entropy in bits (>= 0 when password came
    // from the CSPRNG generator; -1 when edited manually by the user).
    property real generatedEntropyBits: -1
    property bool typeMenuOpen: false
    property int typeMenuIndex: 0

    function applyGenerated(info) {
        if (typeof info === "string") {
            generatedEntropyBits = -1;
            suggestion = info;
        } else if (info && typeof info.password === "string") {
            generatedEntropyBits = Number(info.entropyBits) >= 0 ? Number(info.entropyBits) : -1;
            suggestion = info.password;
        }
        entropyBar.requestPaint();
    }

    function openTypeMenu() {
        const idx = passwordTypes.indexOf(passwordType);
        typeMenuIndex = idx >= 0 ? idx : 0;
        typeMenuOpen = true;
        typePopupBtn.forceActiveFocus();
    }

    function pickTypeIndex(idx) {
        if (idx < 0 || idx >= passwordTypes.length) return;
        passwordType = passwordTypes[idx];
        typeMenuIndex = idx;
        typeMenuOpen = false;
        regenerateRequested(passwordType, passwordLength);
    }

    readonly property real entropyBits: {
        const s = suggestion || "";
        if (!s.length) return 0.0;
        if (generatedEntropyBits >= 0)
            return generatedEntropyBits;
        let pool = 0;
        if (/[a-z]/.test(s)) pool += 26;
        if (/[A-Z]/.test(s)) pool += 26;
        if (/[0-9]/.test(s)) pool += 10;
        if (/[^a-zA-Z0-9]/.test(s)) pool += 32;
        return s.length * Math.log2(Math.max(2, pool));
    }
    readonly property real qualityScore: Math.max(0.0, Math.min(1.0, entropyBits / 80.0))
    property var tips: matchNib
        ? ["Small System Font Text", "Small System Font Text", "Small System Font Text"]
        : (suggestion.length === 0
            ? [qsTr("Click the arrow to generate a strong password."), qsTr("Longer passwords are harder to guess."), qsTr("Mix letters, numbers, and symbols.")]
            : [
                entropyBits >= 60 ? qsTr("Strong password.") : (entropyBits >= 40 ? qsTr("Fair password — try making it longer.") : qsTr("Weak password — increase length or change type.")),
                qsTr("Length: %1 characters · ~%2 bits (%3).").arg(suggestion.length).arg(Math.round(entropyBits)).arg(root.typeLabel(passwordType)),
                qsTr("Press Return to use this password.")
              ])

    signal regenerateRequested(string kind, int length)
    signal usePasswordRequested(string password)
    signal cancelled()

    onSuggestionChanged: entropyBar.requestPaint()
    onGeneratedEntropyBitsChanged: entropyBar.requestPaint()

    Shortcut {
        sequences: ["Escape", "Ctrl+.", "Meta+."]
        enabled: root.visible && (root.typeMenuOpen || !root.hostedInSheet)
        onActivated: {
            if (root.typeMenuOpen)
                root.typeMenuOpen = false;
            else
                root.cancelled();
        }
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && root.typeMenuOpen
        onActivated: root.pickTypeIndex(root.typeMenuIndex)
    }
    Shortcut {
        sequence: "Down"
        enabled: root.visible && root.typeMenuOpen
        onActivated: root.typeMenuIndex = Math.min(root.passwordTypes.length - 1, root.typeMenuIndex + 1)
    }
    Shortcut {
        sequence: "Up"
        enabled: root.visible && root.typeMenuOpen
        onActivated: root.typeMenuIndex = Math.max(0, root.typeMenuIndex - 1)
    }

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnFill: root.dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboGlyph: root.dark ? "#e0e0e0" : "#242424"
    readonly property color trackEmpty: root.dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color tickInk: root.dark ? "#545353" : "#c5c5c5"
    readonly property color sepColor: root.dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color tipsBg: root.dark ? "#565656" : "#ffffff"
    readonly property color tipsBorder: root.dark ? "#353535" : "#e5e5e5"

    // Type row
    Text {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 15; width: 64.5; height: 14
        text: qsTr("Type:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        id: typePopupBtn
        anchors.left: parent.left; anchors.leftMargin: 80.5; y: 12; width: 255.5; height: 20; radius: 5
        color: root.typeMenuOpen ? (root.dark ? "#444242" : "#dadada") : root.ctrlFill
        activeFocusOnTab: true
        Accessible.role: Accessible.ComboBox
        Accessible.name: qsTr("Password type")
        Text { anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: root.typeLabel(root.passwordType); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        Canvas {
            id: popChev
            anchors.right: parent.right; anchors.rightMargin: 5; y: 4; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 4.5); ctx.lineTo(6, 2.0); ctx.lineTo(8.5, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 7.5); ctx.lineTo(6, 10.0); ctx.lineTo(8.5, 7.5); ctx.stroke()
            }
        }
        MouseArea {
            objectName: "pwAssistTypeBtn"
            anchors.fill: parent
            onClicked: {
                if (root.typeMenuOpen)
                    root.typeMenuOpen = false;
                else
                    root.openTypeMenu();
            }
        }
        Keys.onSpacePressed: (ev) => {
            if (!root.typeMenuOpen) root.openTypeMenu();
            else root.pickTypeIndex(root.typeMenuIndex);
            ev.accepted = true;
        }
    }

    // Suggestion row (NSComboBox outer border 79.5,39 257.5×22 radius 5)
    Text {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 43; width: 64.5; height: 14
        text: qsTr("Suggestion:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 79.5; y: 39; width: 257.5; height: 22; radius: 5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            objectName: "pwAssistSuggestionInput"
            anchors.left: parent.left; anchors.leftMargin: 6; anchors.right: parent.right; anchors.rightMargin: 24; y: 0; height: parent.height
            text: root.suggestion; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: TextInput.AlignVCenter
            onTextEdited: {
                root.generatedEntropyBits = -1;
                root.suggestion = text;
            }
        }
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 4; y: 3; width: 19; height: 16; radius: 4; color: root.comboBtnFill
            Canvas {
                id: comboChev
                anchors.centerIn: parent; width: 12; height: 12
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.comboGlyph; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(2.5, 4.2); ctx.lineTo(6, 7.8); ctx.lineTo(9.5, 4.2); ctx.stroke()
                }
            }
            MouseArea {
                objectName: "pwAssistRegenBtn"
                anchors.fill: parent
                onClicked: root.regenerateRequested(root.passwordType, root.passwordLength)
            }
        }
    }

    // Length row (small ticked slider 80.5,72 233.5×18 + length)
    Text {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 74; width: 64.5; height: 14
        text: qsTr("Length:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Item {
        id: lenSlider
        LayoutMirroring.enabled: false
        LayoutMirroring.childrenInherit: true
        anchors.left: parent.left; anchors.leftMargin: 80.5; y: 72; width: 233.5; height: 18
        readonly property real frac: Math.max(0, Math.min(1, (root.passwordLength - 8) / 23.0))
        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(5, lenSlider.frac * (parent.width - 10) + 5); height: 4; radius: 2; color: root.trackFill }
        Repeater {
            model: 24
            Rectangle {
                x: 4.5 + index * (223.5 / 23.0)
                y: 14.5; width: 1.5; height: 2.5; radius: 0.75; color: root.tickInk
            }
        }
        Rectangle {
            x: lenSlider.frac * (parent.width - width); y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#dcdcdc"
        }
        MouseArea {
            objectName: "pwAssistLenSlider"
            anchors.fill: parent
            function applyX(mx) {
                const f = Math.max(0, Math.min(1, (mx - 5) / (lenSlider.width - 10)));
                const next = Math.round(8 + f * 23);
                if (next !== root.passwordLength) {
                    root.passwordLength = next;
                    root.regenerateRequested(root.passwordType, root.passwordLength);
                }
            }
            onPressed: (e) => applyX(e.x)
            onPositionChanged: (e) => { if (pressed) applyX(e.x) }
        }
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 320; y: 74.5; width: 18; height: 13
        text: String(root.passwordLength); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }

    // Quality row + SFEntropyBarView (81, 98.5, 254×21)
    Text {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 102; width: 64.5; height: 14
        text: qsTr("Quality:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Canvas {
        id: entropyBar
        anchors.left: parent.left; anchors.leftMargin: 81; y: 98.5; width: 254; height: 21
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 3.5

            function rrect(x0, y0, rw, rh, rad) {
                ctx.beginPath()
                ctx.moveTo(x0 + rad, y0)
                ctx.lineTo(x0 + rw - rad, y0)
                ctx.arcTo(x0 + rw, y0, x0 + rw, y0 + rad, rad)
                ctx.lineTo(x0 + rw, y0 + rh - rad)
                ctx.arcTo(x0 + rw, y0 + rh, x0 + rw - rad, y0 + rh, rad)
                ctx.lineTo(x0 + rad, y0 + rh)
                ctx.arcTo(x0, y0 + rh, x0, y0 + rh - rad, rad)
                ctx.lineTo(x0, y0 + rad)
                ctx.arcTo(x0, y0, x0 + rad, y0, rad)
                ctx.closePath()
            }

            // Outer bevel frame
            ctx.save()
            rrect(0.5, 0.5, w - 1, h - 1, r)
            ctx.clip()

            var fillW = root.matchNib ? w : Math.max(0, Math.round(w * root.qualityScore))
            if (!root.matchNib) {
                ctx.fillStyle = root.dark ? "#2b2a2a" : "#ececec"
                ctx.fillRect(0, 0, w, h)
            }

            // Top glossy half (y: 1.5..10.5) — slight diagonal tilt matching SFEntropyBarView (.deviceRGB)
            var gTop = ctx.createLinearGradient(0, 1.5, w, 19.5)
            gTop.addColorStop(0.0, "#eb7c6a")
            gTop.addColorStop(0.25, "#fd9d86")
            gTop.addColorStop(0.50, "#ffd092")
            gTop.addColorStop(0.65, "#fff196")
            gTop.addColorStop(0.72, "#fffd98")
            gTop.addColorStop(0.80, "#e0fd92")
            gTop.addColorStop(0.88, "#a2fc8c")
            gTop.addColorStop(0.94, "#66fc86")
            gTop.addColorStop(1.0, "#66fb85")
            ctx.fillStyle = gTop
            ctx.fillRect(0, 1.5, fillW, 9.0)

            // Bottom saturated half (y: 10.5..19.5) — slight diagonal tilt matching SFEntropyBarView (.deviceRGB)
            var gBot = ctx.createLinearGradient(0, 1.5, w, 19.5)
            gBot.addColorStop(0.0, "#e32b0d")
            gBot.addColorStop(0.25, "#ff6b3f")
            gBot.addColorStop(0.50, "#ffc74d")
            gBot.addColorStop(0.65, "#fff753")
            gBot.addColorStop(0.72, "#dffc4b")
            gBot.addColorStop(0.80, "#83fb43")
            gBot.addColorStop(0.88, "#00f936")
            gBot.addColorStop(0.94, "#00f834")
            gBot.addColorStop(1.0, "#00f532")
            ctx.fillStyle = gBot
            ctx.fillRect(0, 10.5, fillW, 9.0)

            // Top bevel highlight + bottom black shadow inside clip
            ctx.fillStyle = "#4b4b4b"
            ctx.fillRect(0, 0.5, w, 0.5)
            ctx.fillStyle = "#666666"
            ctx.fillRect(0, 1.0, w, 0.5)
            ctx.fillStyle = "#000000"
            ctx.fillRect(0, h - 1.5, w, 1.5)
            ctx.restore()

            // Side + outer dark rim
            rrect(0.5, 0.5, w - 1, h - 1, r)
            ctx.strokeStyle = root.dark ? "#1a1919" : "#bbbbbb"
            ctx.lineWidth = 1
            ctx.stroke()
        }
    }

    // Separator (0,127.5 348×1)
    Rectangle { x: 0; y: 127.5; width: 348; height: 1; color: root.sepColor }

    // Tips section
    Text {
        anchors.left: parent.left; anchors.leftMargin: 8; y: 137; width: 66; height: 13
        text: qsTr("Tips:"); color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 10; font.weight: Font.Medium
        horizontalAlignment: Text.AlignLeft; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 10; y: 155; width: 326; height: 60
        color: root.tipsBg; border.width: 1; border.color: root.tipsBorder
        clip: true
        Column {
            anchors.left: parent.left; anchors.leftMargin: 3; anchors.right: parent.right; anchors.rightMargin: 3; y: 2; spacing: 7
            Repeater {
                model: root.tips
                Text { width: parent.width; text: modelData; elide: Text.ElideRight; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; height: 14; verticalAlignment: Text.AlignVCenter }
            }
        }
    }

    // Dismiss backdrop + real dropdown popup menu for Type:
    MouseArea {
        visible: root.typeMenuOpen && !root.matchNib
        anchors.fill: parent
        z: 19
        onClicked: root.typeMenuOpen = false
    }
    Rectangle {
        id: typeMenu
        objectName: "pwAssistTypeMenu"
        visible: root.typeMenuOpen && !root.matchNib
        z: 20
        anchors.left: parent.left; anchors.leftMargin: 80.5; y: 34; width: 255.5
        height: root.passwordTypes.length * 22 + 8
        radius: 6
        color: root.dark ? "#2c2a2a" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#4a4848" : "#d0d0d0"
        Column {
            anchors.fill: parent
            anchors.margins: 4
            Repeater {
                model: root.passwordTypes
                Rectangle {
                    required property int index
                    required property string modelData
                    objectName: "pwAssistTypeItem_" + index
                    width: parent.width; height: 22; radius: 4
                    color: root.typeMenuIndex === index ? (root.dark ? "#0d7eff" : "#007aff") : "transparent"
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 6; width: 12; height: parent.height
                        text: root.passwordType === modelData ? "✓" : ""
                        color: root.typeMenuIndex === index ? "#ffffff" : root.labelInk
                        font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 6; height: parent.height
                        text: root.typeLabel(modelData)
                        color: root.typeMenuIndex === index ? "#ffffff" : root.labelInk
                        font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: root.typeMenuIndex = index
                        onClicked: root.pickTypeIndex(index)
                    }
                }
            }
        }
    }
}

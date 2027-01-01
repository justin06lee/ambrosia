import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import DiskUtility
import "disks.mjs" as Logic

// What Disk Utility asks and tells over its window, which dims under it
// (Look.qml, measured from macOS 27's Erase and First Aid sheets): the
// Erase form (a name, a format, and for a whole disk a scheme), an alert
// that asks before First Aid or says what went wrong, the password of an
// encrypted volume, and the sheet that stays while First Aid or an erase
// runs, with what it did under Show Details; and the Save sheet of a new
// blank image, a Mac's small one (370 wide, measured from macOS 27's with
// a form of our own in it, as Disk Utility's has: Save As and Where over a
// rule, under it the volume's name, the image's size, its format and its
// partition map). Return presses the button in the accent color, Escape
// the other.
Rectangle {
    id: sheets
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property var window
    // "", erase, alert, unlock, progress or image
    property string mode: ""
    onModeChanged: if (mode !== "unlock") { passwordBox.input.text = ""; sheets.onUnlock = null; }
    onVisibleChanged: if (!visible) { passwordBox.input.text = ""; sheets.onUnlock = null; }
    // The field that has the keyboard was reached by Tab.
    property bool tabbed: false
    property string icon: "internal"
    property string title
    property string detail
    // erase
    property var formats: []
    property bool whole: false
    property string format
    property string scheme: "gpt"
    property var onErase: null
    // restore
    property var restoreSources: []
    property string restoreFrom: ""
    property bool restoreNewVolume: false
    property var onRestore: null
    // addVolume (+ optional sizeOptions)
    property var addVolFormats: []
    property string addVolFormat: "apfs"
    property string addVolReserve: ""
    property string addVolReserveUnit: "MB"
    property string addVolQuota: ""
    property string addVolQuotaUnit: "MB"
    property var onAddVolume: null
    // image: the folder it is saved in, and what to do once asked
    property string folder
    property var places: []
    property string imageScheme: "gpt"
    property string imageEncryption: "none"
    property string imageFormat: "raw"
    property var onImage: null
    function localizeScheme(name) {
        if (name === "GUID Partition Map") return qsTr("GUID Partition Map");
        if (name === "Master Boot Record") return qsTr("Master Boot Record");
        if (name === "No partition map") return qsTr("No partition map");
        return String(name ?? "");
    }
    function localizeTrouble(raw) {
        const s = String(raw ?? "");
        if (s === "") return "";
        if (s === "Enter a size, such as 100 MB.")
            return qsTr("Enter a size, such as 100 MB.");
        let m = /^(.+) needs at least (.+)\.$/.exec(s);
        if (m)
            return qsTr("%1 needs at least %2.").arg(m[1]).arg(m[2]);
        m = /^There isn’t enough room there: (.+) available\.$/.exec(s);
        if (m)
            return qsTr("There isn’t enough room there: %1 available.").arg(m[1]);
        return s;
    }

    readonly property double imageBytes: Logic.parseSize(sizeBox.input.text)
    readonly property string imageName: Logic.imageFile(saveBox.input.text)
    readonly property string imageTrouble: mode !== "image" ? "" : sizeBox.input.text.trim() === "" ? ""
        : Logic.imageTrouble(sheets.format, sheets.imageScheme, imageBytes, Disks.roomIn(folder))
    readonly property bool imageReady: imageName !== "" && imageBytes > 0 && imageTrouble === "" && sheets.format !== "" && folder !== ""
    // alert: [{ text, role, primary, cancel }], and what to do with the role
    property var buttons: []
    property var then: null
    // unlock
    property bool wrong: false
    property bool unlocking: false
    property var onUnlock: null
    // progress
    property var lines: []
    property bool running: false
    property bool ok: true
    property bool details: false
    property string doneTitle
    property string doneText

    function askAddVolume(icon, formats, then) {
        sheets.icon = icon;
        sheets.title = qsTr("Add APFS volume to container?");
        sheets.detail = qsTr("APFS volumes share storage space within their container.");
        sheets.addVolFormats = formats && formats.length > 0 ? formats : [
            { text: "APFS", value: "apfs" },
            { text: qsTr("APFS (Encrypted)"), value: "apfs-enc" },
            { text: qsTr("APFS (Case-sensitive)"), value: "apfs-cs" },
            { text: "Btrfs", value: "btrfs" },
            { text: "ext4", value: "ext4" }
        ];
        sheets.addVolFormat = sheets.addVolFormats[0].value;
        sheets.addVolReserve = "";
        sheets.addVolQuota = "";
        sheets.addVolReserveUnit = "MB";
        sheets.addVolQuotaUnit = "MB";
        sheets.onAddVolume = then;
        addVolNameBox.input.text = "Untitled";
        mode = "addVolume";
        addVolNameBox.input.forceActiveFocus();
        addVolNameBox.input.selectAll();
    }
    function askRestore(icon, name, sources, then) {
        sheets.icon = icon;
        sheets.title = qsTr("Restore to “%1”?").arg(name);
        sheets.detail = qsTr("“%1” will be erased and replaced with the data from the volume selected below. You can’t undo this action. Choose the volume you would like to restore to “%1”.").arg(name);
        sheets.restoreSources = sources ?? [];
        sheets.restoreFrom = sources && sources.length > 0 ? sources[0].value : "";
        sheets.restoreNewVolume = false;
        sheets.onRestore = then;
        mode = "restore";
        card.forceActiveFocus();
    }
    function askErase(icon, name, whole, formats, format, then) {
        sheets.icon = icon;
        sheets.title = qsTr("Erase “%1”?").arg(name);
        sheets.detail = whole
            ? qsTr("Erasing “%1” will permanently erase all data stored on it. Keep the device connected until the erase completes. You can’t undo this action.").arg(name)
            : qsTr("Data on “%1” will be deleted, but may still be accessible with recovery tools. Keep the device connected until the erase completes. You can’t undo this action.").arg(name);
        sheets.whole = whole;
        sheets.formats = formats;
        sheets.format = formats.some(entry => entry.type === format) ? format : (formats[0]?.type ?? "");
        sheets.scheme = "gpt";
        sheets.onErase = then;
        nameBox.input.text = whole ? "Untitled" : name;
        mode = "erase";
        nameBox.input.forceActiveFocus();
        nameBox.input.selectAll();
    }
    function askImage(formats, then) {
        sheets.formats = formats;
        sheets.format = formats[0]?.type ?? "";
        sheets.imageScheme = "gpt";
        sheets.onImage = then;
        sheets.places = App.places();
        // Documents, as a Mac's first Save goes; whatever there is otherwise.
        if (sheets.folder === "" || !App.exists(sheets.folder))
            sheets.folder = (sheets.places.find(place => /\/Documents$/.test(place.path)) ?? sheets.places[0])?.path ?? "";
        saveBox.input.text = "Untitled";
        volumeBox.input.text = "Untitled";
        sizeBox.input.text = "100 MB";
        backToImage();
    }
    // The sheet again as it was left (an alert over it said no).
    function backToImage() {
        mode = "image";
        saveBox.input.forceActiveFocus();
        saveBox.input.selectAll();
    }
    function folderChosen(path) {
        if (mode === "image")
            sheets.folder = path;
    }
    function ask(icon, title, detail, buttons, then) {
        sheets.icon = icon;
        sheets.title = title;
        sheets.detail = detail;
        sheets.buttons = buttons;
        sheets.then = then;
        mode = "alert";
        card.forceActiveFocus();
    }
    function askPassword(icon, name, then) {
        sheets.icon = icon;
        sheets.title = qsTr("Enter a password to unlock the disk “%1”.").arg(name);
        sheets.detail = "";
        sheets.wrong = false;
        sheets.unlocking = false;
        sheets.onUnlock = then;
        passwordBox.input.text = "";
        mode = "unlock";
        passwordBox.input.forceActiveFocus();
    }
    function wrongPassword() {
        sheets.unlocking = false;
        sheets.wrong = true;
        passwordBox.input.forceActiveFocus();
        passwordBox.input.selectAll();
    }
    function progress(icon, title, doneTitle, doneText) {
        sheets.icon = icon;
        sheets.title = title;
        sheets.doneTitle = doneTitle;
        sheets.doneText = doneText;
        sheets.lines = [];
        sheets.running = true;
        sheets.ok = true;
        sheets.details = false;
        mode = "progress";
        card.forceActiveFocus();
    }
    function say(line) {
        sheets.lines = sheets.lines.concat([line]);
    }
    function finish(ok, title, text) {
        sheets.running = false;
        sheets.ok = ok;
        sheets.doneTitle = title;
        sheets.doneText = text;
    }
    function close() {
        passwordBox.input.text = "";
        mode = "";
        window.takeKeys();
    }
    function accept() {
        if (mode === "erase") {
            const then = sheets.onErase;
            const name = Logic.labelFor(sheets.format, nameBox.input.text);
            const format = sheets.format, scheme = sheets.whole ? sheets.scheme : "";
            if (format === "")
                return;
            close();
            if (then)
                then(name, format, scheme);
        } else if (mode === "restore") {
            if (sheets.restoreFrom === "")
                return;
            const then = sheets.onRestore;
            const from = sheets.restoreFrom;
            const toNew = sheets.restoreNewVolume;
            close();
            if (then)
                then(from, toNew);
        } else if (mode === "addVolume") {
            const name = addVolNameBox.input.text.trim();
            if (name === "")
                return;
            const then = sheets.onAddVolume;
            const fmt = sheets.addVolFormat;
            const res = sheets.addVolReserve;
            const quo = sheets.addVolQuota;
            close();
            if (then)
                then(name, fmt, res, quo);
        } else if (mode === "sizeOptions") {
            sheets.addVolReserve = reserveBox.input.text.trim();
            sheets.addVolQuota = quotaBox.input.text.trim();
            mode = "addVolume";
            addVolNameBox.input.forceActiveFocus();
        } else if (mode === "image") {
            if (!sheets.imageReady)
                return;
            const then = sheets.onImage;
            const file = sheets.imageName;
            const path = (sheets.folder === "/" ? "" : sheets.folder) + "/" + file;
            const name = Logic.labelFor(sheets.format, volumeBox.input.text);
            const bytes = sheets.imageBytes, format = sheets.format, scheme = sheets.imageScheme;
            close();
            if (then)
                then(path, file, bytes, format, name, scheme);
        } else if (mode === "alert") {
            answer((sheets.buttons.find(button => button.primary) ?? sheets.buttons[0]).role);
        } else if (mode === "unlock") {
            if (passwordBox.input.text === "" || sheets.unlocking)
                return;
            sheets.unlocking = true;
            sheets.wrong = false;
            if (sheets.onUnlock)
                sheets.onUnlock(passwordBox.input.text);
        } else if (mode === "progress" && !sheets.running) {
            close();
        }
    }
    function cancel() {
        if (mode === "alert") {
            const button = sheets.buttons.find(button => button.cancel);
            if (button)
                answer(button.role);
        } else if (mode === "erase" || mode === "unlock" || mode === "image") {
            close();
        } else if (mode === "progress" && !sheets.running) {
            close();
        }
    }
    function answer(role) {
        const then = sheets.then;
        sheets.then = null;
        close();
        if (then)
            then(role);
    }

    visible: mode !== ""
    radius: window.corner
    color: Look.dim
    // Nothing under the card takes a click while it asks.
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: (wheel) => wheel.accepted = true }

    component Field: Rectangle {
        id: fbox
        property alias input: input
        property bool small: false
        property bool forceFocus: false
        property string placeholder: ""
        readonly property bool lit: input.activeFocus || forceFocus
        width: 256
        height: 24
        radius: small ? 5 : 6
        color: Look.field
        border.width: 1
        border.color: lit ? "transparent" : Look.fieldRim
        Rectangle {
            visible: fbox.lit
            anchors.fill: parent
            anchors.margins: -3
            radius: fbox.radius + 3
            color: "transparent"
            border.width: 3
            border.color: Look.focusRing
        }
        Label {
            visible: fbox.placeholder !== "" && input.text === ""
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            text: fbox.placeholder
            font.pixelSize: fbox.small ? 11 : 13
            font.weight: 400
            color: Look.dark ? "#a1a1a1" : "#8b8b8b"
        }
        TextInput {
            id: input
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            horizontalAlignment: TextInput.AlignLeft
            clip: true
            Accessible.role: Accessible.EditableText
            Accessible.name: fbox.placeholder || (input.echoMode === TextInput.Password ? qsTr("Password") : qsTr("Text field"))
            Accessible.passwordEdit: input.echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: fbox.small ? 11 : 13
            font.weight: 400
            font.letterSpacing: Theme.trackingFor(fbox.small ? 11 : 13, text)
            font.variableAxes: ({ "opsz": fbox.small ? 11 : 13 })
            color: Theme.color.label.primary
            selectionColor: Theme.accentName === "blue" ? (Look.dark ? "#3f638b" : "#b3d7ff") : Theme.textHighlight
            selectedTextColor: Look.dark ? "#ffffff" : "#000000"
            renderType: Text.NativeRendering
            selectByMouse: true
            activeFocusOnTab: true
            // Reached by Tab, what it holds is selected, as on a Mac.
            onActiveFocusChanged: {
                if (!activeFocus)
                    return;
                if (sheets.tabbed)
                    selectAll();
                sheets.tabbed = false;
            }
            // Tab, on its way to the next field: seen, not taken.
            Keys.onTabPressed: (event) => { sheets.tabbed = true; event.accepted = false; }
            Keys.onBacktabPressed: (event) => { sheets.tabbed = true; event.accepted = false; }
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheets.accept(); }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheets.accept(); }
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } sheets.cancel(); }
        }
    }
    component SaveName: Label {
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: 109.5
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 13
        color: Look.note
    }
    component FormName: Label {
        anchors.left: parent.left
        anchors.leftMargin: 8
        width: 87.5
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 11
    }
    component FieldName: Label {
        anchors.left: parent.left
        anchors.leftMargin: 12
        width: 126
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 13
    }

    Rectangle {
        id: card
        readonly property bool narrow: sheets.mode === "alert"
        anchors.centerIn: parent
        // A word under the form makes the sheet longer, downward.
        anchors.verticalCenterOffset: saving && sheets.imageTrouble !== "" ? 12 : 0
        readonly property bool saving: sheets.mode === "image"
        width: narrow ? Look.alertWidth : saving ? Look.saveWidth
             : sheets.mode === "progress" ? 475
             : sheets.mode === "restore" ? 480
             : sheets.mode === "addVolume" ? 421
             : sheets.mode === "sizeOptions" ? 342 : Look.sheetWidth
        height: sheets.mode === "alert" ? Math.max(234, alertBody.height)
              : saving ? 405 + (sheets.imageTrouble !== "" ? 24 : 0)
              : sheets.mode === "erase" ? (sheets.whole ? 258 : 226)
              : sheets.mode === "restore" ? 175
              : sheets.mode === "addVolume" ? 224
              : sheets.mode === "sizeOptions" ? 240
              : sheets.mode === "unlock" ? 150
              : sheets.mode === "progress" ? (sheets.details ? 300 : 142) : 0
        radius: narrow ? Look.alertRadius : Look.sheetRadius
        color: narrow ? Look.alertFill : Look.sheetFill
        border.width: 1
        border.color: narrow ? Look.sheetRim : Look.formRim
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.3
            shadowBlur: 1
            shadowVerticalOffset: 8
            blurMax: 48
        }
        Keys.onReturnPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheets.accept(); }
        Keys.onEnterPressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheets.accept(); }
        Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } sheets.cancel(); }

        DiskIcon {
            visible: !card.saving && sheets.mode !== "sizeOptions"
            anchors.left: parent.left
            anchors.leftMargin: 19
            y: card.narrow ? 20.5 : 19
            kind: sheets.icon
        }
        // macOS 27.3 First Aid completion badge on bottom-right corner of the disk icon.
        Rectangle {
            visible: sheets.mode === "progress" && !sheets.running
            anchors.left: parent.left
            anchors.leftMargin: 53.5
            y: 53
            width: 29
            height: 29
            radius: 14.5
            color: sheets.ok ? "#05c921" : "#ff3b30"
            border.width: 0.5
            border.color: sheets.ok ? "#04a91b" : "#d92f26"
            Shape {
                visible: sheets.ok
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "#ffffff"
                    strokeWidth: 2.6
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    PathSvg { path: "M7.8 15.2l4.4 5.2 9.4-11.2" }
                }
            }
            Label {
                visible: !sheets.ok
                anchors.centerIn: parent
                text: "!"
                font.pixelSize: 17
                font.weight: 700
                color: "#ffffff"
            }
        }

        // A form's words, beside the picture.
        Label {
            id: formTitle
            visible: !card.narrow && !card.saving && sheets.mode !== "sizeOptions"
            anchors.left: parent.left
            anchors.leftMargin: sheets.mode === "restore" ? 90 : 92
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: (sheets.mode === "erase" || sheets.mode === "addVolume") ? 20.5 : (sheets.mode === "progress" || sheets.mode === "restore") ? 20 : 19
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
            text: sheets.title
            font.weight: 700
        }
        Label {
            visible: sheets.mode === "erase" || sheets.mode === "restore" || sheets.mode === "addVolume"
            anchors.left: parent.left
            anchors.leftMargin: sheets.mode === "restore" ? 90 : 92
            y: (sheets.mode === "erase" || sheets.mode === "addVolume") ? 45 : sheets.mode === "restore" ? 44 : 43
            width: sheets.mode === "erase" ? 358 : card.width - (sheets.mode === "restore" ? 90 : 92) - 18
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
            text: sheets.detail
            style: sheets.mode === "addVolume" ? Theme.text.caption : Theme.text.footnote
        }

        // Add APFS Volume (421×224 pt, SUAddAPFSVolumeSheetController.nib)
        Item {
            visible: sheets.mode === "addVolume"
            anchors.fill: parent
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                width: 89.5
                horizontalAlignment: Text.AlignRight
                y: 108.5
                text: qsTr("Name:")
                font.pixelSize: 13
            }
            Field { id: addVolNameBox; anchors.left: parent.left; anchors.leftMargin: 110; y: 103.5; width: 256; height: 25; forceFocus: sheets.mode === "addVolume" && !sheets.tabbed }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                width: 89.5
                horizontalAlignment: Text.AlignRight
                y: 140.5
                text: qsTr("Format:")
                font.pixelSize: 13
            }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 110
                y: 136
                width: 256
                height: 24
                color: Look.formPush
                items: sheets.addVolFormats
                current: sheets.addVolFormat
                onChosen: (value) => sheets.addVolFormat = value
            }
            PushButton {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 180
                width: 111
                height: 24
                text: qsTr("Size Options…")
                onClicked: {
                    reserveBox.input.text = sheets.addVolReserve;
                    quotaBox.input.text = sheets.addVolQuota;
                    sheets.mode = "sizeOptions";
                    reserveBox.input.forceActiveFocus();
                }
            }
        }

        // Size Options sub-sheet (342×240 pt, SUAddAPFSVolumeSheetController.nib)
        Item {
            visible: sheets.mode === "sizeOptions"
            anchors.fill: parent
            Label { anchors.left: parent.left; anchors.leftMargin: 18; y: 20; width: 306; horizontalAlignment: Text.AlignLeft; text: qsTr("Size Options"); font.weight: 700 }
            Label {
                anchors.left: parent.left; anchors.leftMargin: 18; y: 44; width: 300; wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignLeft
                text: qsTr("APFS volumes share storage space within their container. The optional reserve size ensures that amount of storage will remain available for this volume. The optional quota size limits how much storage this volume can allocate.")
                style: Theme.text.footnote
                font.weight: Look.dark ? 500 : 400
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
            }
            Label { anchors.left: parent.left; anchors.leftMargin: 12; width: 125.5; horizontalAlignment: Text.AlignRight; y: 124; text: qsTr("Reserve Size:"); font.pixelSize: 13; font.weight: Look.dark ? 500 : 400 }
            Field { id: reserveBox; anchors.left: parent.left; anchors.leftMargin: 146; y: 120; width: 64; height: 24; placeholder: qsTr("None") }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 218; y: 120; width: 67.5; height: 24; color: Look.formPush
                items: [{ text: "MB", value: "MB" }, { text: "GB", value: "GB" }, { text: "TB", value: "TB" }]
                current: sheets.addVolReserveUnit
                onChosen: (v) => sheets.addVolReserveUnit = v
            }
            Label { anchors.left: parent.left; anchors.leftMargin: 12; width: 125.5; horizontalAlignment: Text.AlignRight; y: 156; text: qsTr("Quota Size:"); font.pixelSize: 13; font.weight: Look.dark ? 500 : 400 }
            Field { id: quotaBox; anchors.left: parent.left; anchors.leftMargin: 146; y: 152; width: 64; height: 24; placeholder: qsTr("None") }
            PrefPopup {
                anchors.left: parent.left; anchors.leftMargin: 218; y: 152; width: 67.5; height: 24; color: Look.formPush
                items: [{ text: "MB", value: "MB" }, { text: "GB", value: "GB" }, { text: "TB", value: "TB" }]
                current: sheets.addVolQuotaUnit
                onChosen: (v) => sheets.addVolQuotaUnit = v
            }
        }

        // Restore: source volume/image pop-up & Image… chooser.
        Item {
            visible: sheets.mode === "restore"
            anchors.fill: parent
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 99
                horizontalAlignment: Text.AlignLeft
                text: qsTr("Restore from:")
                font.pixelSize: 13
                font.weight: Look.dark ? 500 : 400
            }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 110
                y: 95
                width: 270.5
                height: 24
                color: Look.formPush
                items: sheets.restoreSources
                current: sheets.restoreFrom
                onChosen: (value) => sheets.restoreFrom = value
            }
            PushButton {
                anchors.left: parent.left
                anchors.leftMargin: 388.5
                y: 95
                width: 71.5
                height: 24
                text: qsTr("Image…")
                onClicked: if (sheets.window && sheets.window.openImage) sheets.window.openImage()
            }
        }

        // Erase: the name, the format, the scheme.
        Item {
            visible: sheets.mode === "erase"
            anchors.fill: parent
            FieldName { y: 109.5; text: qsTr("Name:") }
            Field { id: nameBox; anchors.left: parent.left; anchors.leftMargin: 145; y: 105; width: 256; height: 25; forceFocus: sheets.mode === "erase" && !sheets.tabbed }
            FieldName { y: 141.5; text: qsTr("Format:") }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 145
                y: 138
                width: 256
                color: Look.formPush
                items: sheets.formats.map(entry => ({ text: entry.name, value: entry.type }))
                current: sheets.format
                onChosen: (value) => sheets.format = value
            }
            FieldName { visible: sheets.whole; y: 173.5; text: qsTr("Scheme:") }
            PrefPopup {
                visible: sheets.whole
                anchors.left: parent.left
                anchors.leftMargin: 145
                y: 170
                width: 256
                color: Look.formPush
                items: Logic.schemes.map(entry => ({ text: sheets.localizeScheme(entry.name), value: entry.key }))
                current: sheets.scheme
                onChosen: (value) => sheets.scheme = value
            }
        }

        // A new image: Save As, Tags and Where, a rule, the two form groups, a rule.
        Item {
            id: saveForm
            visible: card.saving
            anchors.fill: parent
            SaveName { y: 24; text: qsTr("Save As:") }
            Field { id: saveBox; anchors.left: parent.left; anchors.leftMargin: 129.5; y: 19; width: 232; height: 26 }
            SaveName { y: 60.5; text: qsTr("Tags:") }
            Field { id: tagsBox; anchors.left: parent.left; anchors.leftMargin: 129.5; y: 55; width: 232; height: 27 }
            SaveName { y: 97; text: qsTr("Where:") }
            PrefPopup {
                id: wherePopup
                anchors.left: parent.left
                anchors.leftMargin: 130.5
                y: 93
                width: 198
                height: 24
                color: Look.formPush
                textInset: 31
                // Tab goes from field to field, as on a Mac.
                activeFocusOnTab: false
                // Where it goes, the places at hand, and any other.
                items: (sheets.places.some(place => place.path === sheets.folder) || sheets.folder === "" ? []
                            : [{ text: App.folderName(sheets.folder), value: sheets.folder }, { text: "" }])
                    .concat(sheets.places.map(place => ({ text: place.name, value: place.path })))
                    .concat([{ text: "" }, { text: qsTr("Other…"), value: "other:" }])
                current: sheets.folder
                onChosen: (value) => {
                    if (value === "other:") {
                        if (sheets.window) sheets.window.pendingFolderOp = "";
                        App.chooseFolder(sheets.folder);
                    } else {
                        sheets.folder = value;
                    }
                }
                Shape {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    y: 5.5
                    width: 15
                    height: 13
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: -1
                        fillColor: "#3aaaf6"
                        PathSvg { path: "M1.5 0.5h3.8c.5 0 .9.2 1.2.6l.8 1.0H13.5c.8 0 1.5.7 1.5 1.5v7.9c0 .8-.7 1.5-1.5 1.5h-12C.7 13 0 12.3 0 11.5V2C0 1.2.7.5 1.5.5z" }
                    }
                    ShapePath {
                        strokeWidth: 0.5
                        strokeColor: "#2e96dc"
                        fillColor: "#63c8ff"
                        PathSvg { path: "M1.5 3.3h12c.8 0 1.5.7 1.5 1.5v6.7c0 .8-.7 1.5-1.5 1.5h-12C.7 13 0 12.3 0 11.5V4.8c0-.8.7-1.5 1.5-1.5z" }
                    }
                }
            }
            // Any other folder, in the panel that shows them all.
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 336.5
                y: 93
                width: 24
                height: 24
                radius: 6
                color: more.pressed ? Look.pressed : wherePopup.color
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Choose another folder")
                Glyph {
                    anchors.centerIn: parent
                    name: "chevronDown"
                    size: 13
                    weight: 2
                }
                MouseArea {
                    id: more
                    anchors.fill: parent
                    onClicked: {
                        if (sheets.window) sheets.window.pendingFolderOp = "";
                        App.chooseFolder(sheets.folder);
                    }
                }
            }
            Rectangle { y: 136.5; width: parent.width; height: 1; color: Look.saveRule }
            FormName { y: 162; text: qsTr("Name:") }
            Field { id: volumeBox; anchors.left: parent.left; anchors.leftMargin: 101; y: 157; width: 311; height: 24; small: true }
            FormName { y: 189; text: qsTr("Size:") }
            Field {
                id: sizeBox
                anchors.left: parent.left
                anchors.leftMargin: 101
                y: 184
                width: 311
                height: 24
                small: true
            }
            // Written out as a Mac writes a size, once typed.
            Connections {
                target: sizeBox.input
                function onEditingFinished() {
                    if (sheets.imageBytes > 0)
                        sizeBox.input.text = Logic.sizeText(sheets.imageBytes);
                }
            }
            FormName { y: 215.5; text: qsTr("Format:") }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 102
                y: 212
                width: 309
                small: true
                color: Look.formPush
                activeFocusOnTab: false
                items: sheets.formats.map(entry => ({ text: entry.name, value: entry.type }))
                current: sheets.format
                onChosen: (value) => sheets.format = value
            }
            Rectangle { anchors.left: parent.left; anchors.leftMargin: 12; y: 238.5; width: 399; height: 1; color: Look.saveRule }
            FormName { y: 250.5; text: qsTr("Encryption:") }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 102
                y: 247
                width: 309
                small: true
                color: Look.formPush
                activeFocusOnTab: false
                items: [
                    { text: qsTr("None"), value: "none" },
                    { text: qsTr("128-bit AES encryption"), value: "aes128" },
                    { text: qsTr("256-bit AES encryption"), value: "aes256" },
                ]
                current: sheets.imageEncryption
                onChosen: (value) => sheets.imageEncryption = value
            }
            FormName { y: 277.5; text: qsTr("Partitions:") }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 102
                y: 274
                width: 309
                small: true
                color: Look.formPush
                activeFocusOnTab: false
                items: Logic.imageSchemes.map(entry => ({ text: sheets.localizeScheme(entry.name), value: entry.key }))
                current: sheets.imageScheme
                onChosen: (value) => sheets.imageScheme = value
            }
            FormName { y: 304.5; text: qsTr("Image Format:") }
            PrefPopup {
                anchors.left: parent.left
                anchors.leftMargin: 102
                y: 301
                width: 309
                small: true
                color: Look.formPush
                activeFocusOnTab: false
                items: [
                    { text: qsTr("RAW Image"), value: "raw" },
                    { text: qsTr("read/write disk image"), value: "udrw" },
                    { text: qsTr("sparse disk image"), value: "udsp" },
                ]
                current: sheets.imageFormat
                onChosen: (value) => sheets.imageFormat = value
            }
            Label {
                visible: sheets.imageTrouble !== ""
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 325
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: sheets.localizeTrouble(sheets.imageTrouble)
                style: Theme.text.footnote
                color: Look.dark ? "#ff6961" : "#d70015"
            }
            Rectangle { y: card.height - 65.5; width: parent.width; height: 1; color: Look.saveRule }
        }

        // The password.
        Item {
            visible: sheets.mode === "unlock"
            anchors.fill: parent
            FieldName { width: 148; y: 62; text: qsTr("Password:") }
            Field { id: passwordBox; anchors.left: parent.left; anchors.leftMargin: 167; y: 58; input.echoMode: TextInput.Password; input.Accessible.passwordEdit: true; input.enabled: !sheets.unlocking }
            Label {
                visible: sheets.wrong
                anchors.left: parent.left
                anchors.leftMargin: 167
                y: 86
                horizontalAlignment: Text.AlignLeft
                text: qsTr("That password didn’t unlock it.")
                style: Theme.text.footnote
                color: Look.dark ? "#ff6961" : "#d70015"
            }
        }

        // While it runs: a bar that goes to and fro. Then what it did.
        Item {
            visible: sheets.mode === "progress"
            anchors.fill: parent
            Rectangle {
                id: track
                anchors.left: parent.left
                anchors.leftMargin: 92
                y: 50
                width: 363
                height: 8
                radius: 4
                color: Look.dark ? "#3f3e3e" : "#f2f2f2"
                border.width: 0.5
                border.color: Look.dark ? "#4b4a4a" : "#e3e3e3"
                clip: true
                Item {
                    anchors.fill: parent
                    LayoutMirroring.enabled: false
                    Rectangle {
                        id: runner
                        visible: sheets.running
                        x: Theme.reduceMotion ? (track.width - width) / 2 : 0
                        width: 110
                        height: parent.height
                        radius: 4
                        color: Theme.accent.bg
                        SequentialAnimation on x {
                            running: sheets.running && sheets.mode === "progress" && sheets.visible && !Theme.reduceMotion
                            loops: Animation.Infinite
                            NumberAnimation { from: -110; to: track.width; duration: 1400; easing.type: Easing.InOutSine }
                        }
                    }
                    Rectangle {
                        visible: !sheets.running
                        anchors.left: parent.left
                        y: 0
                        width: 5
                        height: parent.height
                        radius: 4
                        color: "#077bff"
                    }
                }
            }
            Label {
                visible: !sheets.running
                anchors.left: parent.left
                anchors.leftMargin: 92
                anchors.right: parent.right
                anchors.rightMargin: 20
                y: 72
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
                text: sheets.doneTitle + (sheets.doneText !== "" ? " " + sheets.doneText : "")
                style: Theme.text.footnote
                font.weight: 400
                color: Theme.color.label.primary
            }
            Item {
                anchors.left: parent.left
                anchors.leftMargin: 24
                y: 101
                width: showLabel.implicitWidth + 24
                height: 18
                Glyph {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    name: sheets.details ? "chevronDown" : "chevronRight"
                    size: 11
                    color: Look.dark ? "#9d9d9d" : "#9c9c9c"
                }
                Label {
                    id: showLabel
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    text: sheets.details ? qsTr("Hide Details") : qsTr("Show Details")
                    style: Theme.text.footnote
                    font.weight: 400
                    color: Theme.color.label.primary
                }
                MouseArea { anchors.fill: parent; onClicked: sheets.details = !sheets.details }
            }
            Rectangle {
                visible: sheets.details
                anchors.left: parent.left
                anchors.leftMargin: 20
                y: 132
                width: 435
                height: 148
                radius: 6
                color: Look.logFill
                border.width: 0.5
                border.color: Look.fieldRim
                Flickable {
                    id: log
                    anchors.fill: parent
                    anchors.margins: 8
                    contentHeight: logText.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Controls.ScrollBar.vertical: ScrollThumb {}
                    onContentHeightChanged: contentY = Math.max(0, contentHeight - height)
                    Label {
                        id: logText
                        width: log.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.Wrap
                        text: sheets.lines.join("\n")
                        style: Theme.text.footnote
                        lineHeight: 1.15
                    }
                }
            }
        }

        // A form's buttons, at its foot from the right.
        Row {
            visible: !card.narrow
            anchors.right: parent.right
            anchors.rightMargin: card.saving ? 20.5 : 20
            y: card.height - (card.saving ? 44 : 20 + 24)
            spacing: card.saving ? 8 : 12
            PushButton {
                visible: sheets.mode !== "progress" && sheets.mode !== "sizeOptions"
                width: card.saving ? 79 : sheets.mode === "restore" ? 71.5 : 70
                height: 24
                text: qsTr("Cancel")
                onClicked: sheets.cancel()
            }
            PushButton {
                width: card.saving ? 79 : sheets.mode === "restore" ? 71.5 : 70
                height: 24
                primary: sheets.mode !== "erase" && sheets.mode !== "restore"
                enabled: sheets.mode === "progress" ? !sheets.running
                       : sheets.mode === "unlock" ? passwordBox.input.text !== "" && !sheets.unlocking
                       : sheets.mode === "restore" || sheets.mode === "addVolume" || sheets.mode === "sizeOptions" ? true
                       : card.saving ? sheets.imageReady
                       : sheets.format !== ""
                text: sheets.mode === "erase" ? qsTr("Erase")
                    : sheets.mode === "restore" ? qsTr("Restore")
                    : sheets.mode === "addVolume" ? qsTr("Add")
                    : sheets.mode === "sizeOptions" ? qsTr("OK")
                    : sheets.mode === "unlock" ? qsTr("Unlock")
                    : card.saving ? qsTr("Save") : qsTr("Done")
                onClicked: sheets.accept()
            }
        }

        // An alert: its words under the picture, its buttons side by side.
        Column {
            id: alertBody
            visible: card.narrow
            anchors.left: parent.left
            anchors.leftMargin: 23
            anchors.right: parent.right
            anchors.rightMargin: 23
            topPadding: 102.5
            bottomPadding: 16
            spacing: 10
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
                text: sheets.title
                font.weight: 700
                lineHeightMode: Text.FixedHeight
                lineHeight: 16
            }
            Label {
                width: parent.width
                visible: sheets.detail !== ""
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.Wrap
                text: sheets.detail
                lineHeightMode: Text.FixedHeight
                lineHeight: 16
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 7
                spacing: 8
                Repeater {
                    model: sheets.buttons
                    PushButton {
                        required property var modelData
                        width: sheets.buttons.length === 1 ? 228 : 110
                        height: 28
                        radius: 14
                        alert: true
                        text: modelData.text
                        primary: !!modelData.primary
                        onClicked: sheets.answer(modelData.role)
                    }
                }
            }
        }
    }
}

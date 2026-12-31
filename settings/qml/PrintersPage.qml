import QtQuick
import Ambrosia
import Settings

// Printers & Scanners, after macOS 26's pane: the default printer and paper
// size, the printers (CUPS's own and those it finds on the network, which
// print without being added), each with a sheet, and adding one by its
// address. Left out: scanners and faxes, a printer's queue window, Options &
// Supplies… and sharing a printer (nothing here does them), and choosing a
// driver (only driverless printers are added).
Page {
    id: page

    Component.onCompleted: {
        Printers.clearError();
        Printers.read();
    }
    Timer {
        interval: 5000
        running: page.visible
        repeat: true
        onTriggered: Printers.read()
    }

    // The printer whose sheet is open.
    property string shownName: ""
    readonly property var shown: Printers.printers.find(each => each.name === shownName) ?? null
    function status(printer) {
        const state = printer.state === "printing" ? (printer.jobs > 1 ? qsTr("Printing, %1 jobs").arg(printer.jobs) : qsTr("Printing"))
            : printer.state === "stopped" ? qsTr("Paused")
            : printer.state === "nearby" ? qsTr("On the network") : qsTr("Idle");
        return printer.isDefault ? qsTr("%1, Default").arg(state) : state;
    }

    Box {
        objectName: "printersErrorBanner"
        visible: (Printers.lastError || "") !== ""
        Item {
            width: parent.width
            height: 36
            Label {
                objectName: "printersErrorLabel"
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: dismissErrBtn.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                style: Theme.text.caption
                color: Theme.color.palette.red
                text: Printers.lastError || ""
            }
            PushButton {
                id: dismissErrBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Dismiss")
                onClicked: Printers.clearError()
            }
        }
    }
    Box {
        FormRow {
            contentOffset: -0.5
            label: qsTr("Default printer")
            PopUpButton {
                items: [{ text: qsTr("Last Printer Used"), value: "" }].concat(Printers.printers.map(each => ({ text: each.title, value: each.name })))
                current: Printers.defaultPrinter
                onChosen: (value) => Printers.defaultPrinter = value
            }
        }
        FormRow {
            contentOffset: -0.5
            label: qsTr("Default paper size")
            PopUpButton {
                items: Printers.papers
                current: Printers.paper
                onChosen: (value) => Printers.paper = value
            }
        }
    }
    Box {
        Item {
            visible: Printers.printers.length === 0
            width: parent.width
            height: 36
            Label {
                anchors.centerIn: parent
                style: Theme.text.caption
                text: Printers.running ? qsTr("No Printers") : qsTr("Printing isn't running on this computer")
                color: Theme.color.label.secondary
            }
        }
        Repeater {
            model: Printers.printers
            Item {
                id: row
                required property var modelData
                width: parent ? parent.width : Look.boxWidth
                height: 52
                PaneIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: Look.boxPadding
                    anchors.verticalCenter: parent.verticalCenter
                    size: 32
                    glyph: "printer"
                    tint: "gray"
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 50
                    anchors.right: info.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Label {
                        width: parent.width
                        text: row.modelData.title
                        elide: Text.ElideRight
                    }
                    Label {
                        width: parent.width
                        text: page.status(row.modelData)
                        style: Theme.text.caption
                        color: Theme.color.label.secondary
                        elide: Text.ElideRight
                    }
                }
                InfoButton {
                    id: info
                    objectName: "printerInfoBtn_" + row.modelData.name
                    anchors.right: parent.right
                    anchors.rightMargin: Look.boxPadding + 2
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: {
                        page.shownName = row.modelData.name;
                        printerSheet.open = true;
                    }
                }
            }
        }
    }
    Item {
        width: parent.width
        height: Look.popupHeight + 9.5
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10
            PushButton {
                objectName: "addPrinterBtn"
                onWindow: true
                enabled: Printers.running
                text: qsTr("Add Printer, Scanner, or Fax…")
                onClicked: addSheet.show()
            }
            HelpButton {}
        }
    }

    // A printer's sheet: what and where it is, a test page, and removing it
    // if it's a queue of this computer's.
    Sheet {
        id: printerSheet
        objectName: "printerInfoSheet"
        settings: page.settings
        sheetWidth: 500
        below: 24
        property string editedTitle: ""
        property string editedLocation: ""
        property bool infoDirty: false
        onOpenChanged: {
            if (open) {
                editedTitle = page.shown?.title ?? "";
                editedLocation = page.shown?.location ?? "";
                infoDirty = false;
            }
        }
        onAccepted: {
            if (infoDirty && (page.shown?.added ?? false) && page.shownName !== "")
                Printers.updatePrinterInfo(page.shownName, editedTitle, editedLocation);
            close();
        }
        Row {
            spacing: 14
            PaneIcon {
                size: 52
                glyph: "printer"
                tint: "gray"
            }
            Column {
                width: 500 - 2 * Look.margin - 66
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Label {
                    width: parent.width
                    text: page.shown?.title ?? ""
                    style: Theme.text.title3
                    elide: Text.ElideRight
                }
                Label {
                    text: page.shown ? page.status(page.shown) : ""
                    color: Theme.color.label.secondary
                }
            }
        }
        Box {
            width: parent.width
            PrinterInfoGeneralPane {
                id: printerGeneralPane
                objectName: "printerGeneralPane"
                width: parent.width
                height: 182
                embedded: true
                dark: Look.dark
                canEdit: page.shown?.added ?? false
                printerName: printerSheet.editedTitle
                printerLocation: printerSheet.editedLocation
                printerModel: page.shown?.model ?? ""
                deviceName: page.shown?.name ?? ""
                fifthLabel: qsTr("Address")
                driverVersion: page.shown?.address ?? ""
                onFieldEdited: (fieldName, value) => {
                    if (fieldName === "name")
                        printerSheet.editedTitle = value;
                    else if (fieldName === "location")
                        printerSheet.editedLocation = value;
                    printerSheet.infoDirty = true;
                }
            }
            FormRow {
                visible: page.shown?.added ?? false
                label: qsTr("Share this printer on the network")
                Switch {
                    checked: page.shown?.shared ?? false
                    onToggled: Printers.setShared(page.shownName, !checked)
                }
            }
            PrinterWebPageActionRow {
                objectName: "printerWebPageRow"
                width: parent.width
                embedded: true
                dark: Look.dark
                enabled: (page.shown?.webUrl ?? "") !== ""
                onOpenPrinterWebPageRequested: {
                    const url = page.shown?.webUrl ?? "";
                    if (url !== "")
                        App.run("xdg-open", [url]);
                }
            }
        }
        // macOS Options & Supplies ▸ live CUPS ink/toner Supply Levels (hidden when unreported).
        Box {
            visible: (page.shown?.markers?.length ?? 0) > 0
            width: parent.width
            FormRow {
                label: qsTr("Supply Levels")
                Item { width: 1; height: 1 }
            }
            Repeater {
                model: page.shown?.markers ?? []
                Item {
                    required property var modelData
                    readonly property int pct: Number(modelData.level)
                    readonly property bool isStatusOnly: isNaN(pct) || pct < 0
                    width: parent ? parent.width : 400
                    height: 28
                    PrinterSupplyLevelRow {
                        objectName: "printerSupplyRow_" + (parent.modelData.name ?? "")
                        visible: !parent.isStatusOnly
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        embedded: true
                        supplyName: parent.modelData.name ?? ""
                        statusOnly: false
                        level: parent.isStatusOnly ? 0 : Math.max(0, Math.min(100, parent.pct)) / 100
                        warning: !parent.isStatusOnly && parent.pct <= 15
                        supplyColor: parent.modelData.color ?? "#1c1c1e"
                    }
                    PrinterSupplyStatusRow {
                        objectName: "printerSupplyStatusRow_" + (parent.modelData.name ?? "")
                        visible: parent.isStatusOnly
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        embedded: true
                        dark: Look.dark
                        supplyName: parent.modelData.name ?? ""
                        statusText: parent.pct === -3 ? qsTr("OK") : qsTr("Unknown")
                    }
                }
            }
        }
        // Live Print Queue jobs with per-job cancel and Cancel All (hidden when queue is idle).
        Box {
            visible: (page.shown?.activeJobs?.length ?? 0) > 0
            width: parent.width
            FormRow {
                label: qsTr("Print Queue (%1)").arg(page.shown?.activeJobs?.length ?? 0)
                PushButton {
                    text: qsTr("Cancel All")
                    onClicked: Printers.cancelAllJobs(page.shownName)
                }
            }
            Repeater {
                model: page.shown?.activeJobs ?? []
                FormRow {
                    required property var modelData
                    label: modelData.title
                    PushButton {
                        text: qsTr("Cancel")
                        onClicked: Printers.cancelJob(page.shownName, modelData.id)
                    }
                }
            }
        }
        leading: [
            PushButton {
                visible: page.shown?.added ?? false
                text: qsTr("Remove Printer…")
                onClicked: removeSheet.open = true
            },
            PushButton {
                visible: page.shown?.added ?? false
                text: page.shown?.state === "stopped" ? qsTr("Resume") : qsTr("Pause")
                onClicked: Printers.setPaused(page.shownName, page.shown?.state !== "stopped")
            }
        ]
        trailing: [
            PushButton {
                objectName: "printerUtilityBtn"
                text: qsTr("Utility…")
                onClicked: utilitySheet.open = true
            },
            PushButton {
                text: qsTr("Print Test Page")
                onClicked: Printers.printTestPage(page.shownName)
            },
            PushButton {
                objectName: "printerDoneBtn"
                text: qsTr("Done")
                primary: true
                minimumWidth: 70
                onClicked: printerSheet.accepted()
            }
        ]
    }

    Sheet {
        id: utilitySheet
        objectName: "printerUtilitySheet"
        settings: page.settings
        chromeless: true
        sheetWidth: 500
        onAccepted: close()
        PrinterUtilityActionsPane {
            objectName: "printerUtilityPane"
            cleanPrintHeadsEnabled: false
            openUtilityEnabled: (page.shown?.webUrl ?? "") !== ""
            onOpenUtilityClicked: {
                const url = page.shown?.webUrl ?? "";
                if (url !== "")
                    App.run("xdg-open", [url]);
                utilitySheet.close();
            }
            onPrintTestPageClicked: {
                if (page.shownName !== "")
                    Printers.printTestPage(page.shownName);
                utilitySheet.close();
            }
        }
    }

    Sheet {
        id: removeSheet
        settings: page.settings
        sheetWidth: 400
        below: 24
        onAccepted: {
            Printers.remove(page.shownName);
            close();
            printerSheet.close();
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            font.weight: 600
            text: qsTr("Remove the printer “%1”?").arg(page.shown?.title ?? "")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            color: Theme.color.label.secondary
            text: qsTr("Its waiting jobs are canceled. You can add it again later.")
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                minimumWidth: 88
                onClicked: removeSheet.close()
            },
            PushButton {
                text: qsTr("Remove Printer")
                primary: true
                minimumWidth: 88
                onClicked: removeSheet.accepted()
            }
        ]
    }

    // Adding a printer: macOS Add Printer Default (mDNS/Bonjour) & IP (AirPrint/IPP/LPD/Socket) tabs.
    Sheet {
        id: addSheet
        objectName: "addPrinterSheet"
        settings: page.settings
        sheetWidth: 520
        below: 20
        closeOnEscape: !ipPane.protocolMenuOpen
        acceptOnReturn: !ipPane.protocolMenuOpen

        property int activeTab: 0 // 0 = Default (discovered nearby), 1 = IP
        property string problem: ""
        readonly property var nearbyList: Printers.printers
            .filter(p => p.state === "nearby")
            .map(p => ({
                name: p.title || p.name || "",
                kind: p.model || qsTr("Bonjour"),
                address: p.address || p.name || "",
                location: p.location || "",
                driver: p.model || qsTr("Generic IPP Everywhere")
            }))
        readonly property bool ready: !Printers.adding && (
            activeTab === 0
                ? defaultPane.selectedPrinter !== null
                : ipPane.address.trim() !== ""
        )
        function show() {
            activeTab = nearbyList.length > 0 ? 0 : 1;
            defaultPane.searchQuery = "";
            defaultPane.selectedIndex = -1;
            defaultPane.printerName = "";
            defaultPane.printerLocation = "";
            defaultPane.driverName = "";
            ipPane.address = "";
            ipPane.protocolIndex = 0;
            ipPane.queue = "";
            ipPane.printerName = "";
            ipPane.printerLocation = "";
            ipPane.driverName = "";
            ipPane.inspectorEnabled = false;
            ipPane.nameTyped = false;
            problem = "";
            open = true;
            if (activeTab === 1)
                ipPane.focusAddress();
            else
                defaultPane.focusSearch();
        }
        onOpenChanged: {
            if (!open) {
                ipPane.protocolMenuOpen = false;
                if (Printers.adding)
                    Printers.cancelAdd();
            }
        }
        onAccepted: {
            if (!ready)
                return;
            problem = "";
            if (activeTab === 0 && defaultPane.selectedPrinter) {
                Printers.add(
                    defaultPane.selectedPrinter.address,
                    defaultPane.printerName.trim() || defaultPane.selectedPrinter.name,
                    defaultPane.printerLocation.trim()
                );
            } else {
                Printers.add(
                    ipPane.buildUri(),
                    ipPane.printerName.trim(),
                    ipPane.printerLocation.trim()
                );
            }
        }
        Connections {
            target: Printers
            function onAddDone(ok, message) {
                if (!addSheet.open)
                    return;
                if (ok)
                    addSheet.close();
                else
                    addSheet.problem = message;
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            PushButton {
                objectName: "addPrinterTab_default"
                text: qsTr("Default")
                primary: addSheet.activeTab === 0
                onClicked: {
                    addSheet.activeTab = 0;
                    defaultPane.focusSearch();
                }
            }
            PushButton {
                objectName: "addPrinterTab_ip"
                text: qsTr("IP")
                primary: addSheet.activeTab === 1
                onClicked: {
                    addSheet.activeTab = 1;
                    ipPane.focusAddress();
                }
            }
        }

        AddPrinterDefaultPane {
            id: defaultPane
            objectName: "addPrinterDefaultPane"
            visible: addSheet.activeTab === 0
            anchors.horizontalCenter: parent.horizontalCenter
            dark: Look.dark
            printers: addSheet.nearbyList
        }

        AddPrinterIpPane {
            id: ipPane
            objectName: "addPrinterIpPane"
            visible: addSheet.activeTab === 1
            anchors.horizontalCenter: parent.horizontalCenter
            dark: Look.dark
        }

        PrinterQueueProgressBar {
            objectName: "printerQueueProgressBar"
            visible: Printers.adding
            anchors.horizontalCenter: parent.horizontalCenter
            embedded: true
            dark: Look.dark
            spinning: Printers.adding
            statusText: qsTr("Setting up “%1”…").arg(
                addSheet.activeTab === 0
                    ? (defaultPane.printerName || qsTr("Printer"))
                    : (ipPane.printerName || ipPane.address || qsTr("Printer"))
            )
            onCancelClicked: {
                Printers.cancelAdd();
                addSheet.close();
            }
        }

        Label {
            width: parent.width
            visible: addSheet.problem !== ""
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.palette.red
            text: addSheet.problem
        }
        trailing: [
            PushButton {
                objectName: "addPrinterCancelBtn"
                text: qsTr("Cancel")
                onClicked: {
                    if (Printers.adding)
                        Printers.cancelAdd();
                    addSheet.close();
                }
            },
            PushButton {
                objectName: "addPrinterSubmitBtn"
                text: qsTr("Add")
                primary: true
                minimumWidth: 70
                enabled: addSheet.ready
                onClicked: addSheet.accepted()
            }
        ]
    }
}

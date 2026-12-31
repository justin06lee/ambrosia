import QtQuick
import Ambrosia
import Settings

// Bluetooth, as System Settings lays it out: the pane's own box (its icon,
// name, what it does and its switch) with how others see this computer
// under it, discoverable while the pane is open; then the devices paired
// with it, and those in range, each connected or disconnected where
// pointed, a paired one's ⓘ opening its sheet (rename, forget). All of it
// BlueZ's (src/bluetooth.cpp); pairing codes come from the session's agent
// (bluedevil). Left out: the help button and Learn more….
Page {
    id: page

    Component.onCompleted: Bluetooth.watching = Qt.binding(() => page.visible && Bluetooth.enabled)
    Component.onDestruction: Bluetooth.watching = false

    property string errorText: ""

    function toggle(device) {
        errorText = "";
        if (!Bluetooth.available && Bluetooth.ready) {
            noHwSheet.open = true;
            return;
        }
        if (!Bluetooth.enabled) {
            hwOffSheet.open = true;
            return;
        }
        if (device.connected)
            Bluetooth.disconnectDevice(device.address);
        else
            Bluetooth.connectDevice(device.address);
    }

    Box {
        objectName: "btErrorBanner"
        visible: page.errorText !== ""
        Item {
            width: parent.width
            height: 36
            Label {
                objectName: "btErrorLabel"
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: btDismissErrBtn.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                style: Theme.text.caption
                color: Theme.color.palette.red
                text: page.errorText
            }
            PushButton {
                id: btDismissErrBtn
                objectName: "btErrorDismissBtn"
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Dismiss")
                onClicked: page.errorText = ""
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 68
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 12
                size: 28
                glyph: "bluetooth"
                tint: "blue"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                y: 11
                text: qsTr("Bluetooth")
                font.weight: 600
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: btSwitch.left
                anchors.rightMargin: 12
                y: 28
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                style: Theme.text.caption
                color: Theme.color.label.secondary
                textFormat: Text.RichText
                text: qsTr("Connect to accessories you can use for activities such as streaming music, typing, and gaming.")
                    + " <a href='help' style='text-decoration:none; color:" + (Look.dark ? "#429cff" : "#007aff") + ";'>" + qsTr("Learn more…") + "</a>"
                onLinkActivated: if (page.settings && page.settings.showHelp) page.settings.showHelp("bluetooth")
            }
            Switch {
                id: btSwitch
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 9
                large: true
                animated: Bluetooth.ready
                enabled: !Bluetooth.blocked
                checked: Bluetooth.enabled
                onToggled: Bluetooth.setEnabled(!Bluetooth.enabled)
                Accessible.name: qsTr("Bluetooth")
            }
        }
        Item {
            width: parent.width
            height: 50
            visible: Bluetooth.enabled
            Label {
                id: note
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 10
                horizontalAlignment: Text.AlignLeft
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 15
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("This computer is discoverable as “%1” while Bluetooth Settings is open.").arg(Bluetooth.name)
            }
        }
    }

    SectionHeading {
        visible: myDevices.visible
        text: qsTr("My Devices")
    }
    Box {
        id: myDevices
        visible: Bluetooth.enabled && Bluetooth.devices.length > 0
        Repeater {
            model: Bluetooth.devices
            DeviceRow {
                required property var modelData
                device: modelData
                paired: true
                onToggle: page.toggle(modelData)
                onInfo: {
                    deviceSheet.device = Bluetooth.details(modelData.address);
                    deviceSheet.open = true;
                }
            }
        }
    }
    Item {
        visible: Bluetooth.enabled
        width: Look.boxWidth
        height: Look.help
        HelpButton {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    SectionHeading {
        visible: Bluetooth.enabled
        text: qsTr("Nearby Devices")
        Spinner {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            running: Bluetooth.discovering
        }
    }
    Box {
        visible: Bluetooth.enabled
        Item {
            width: parent.width
            height: 36
            visible: Bluetooth.nearby.length === 0
            Label {
                anchors.centerIn: parent
                color: Theme.color.label.secondary
                text: qsTr("Searching…")
            }
        }
        Repeater {
            model: Bluetooth.nearby
            DeviceRow {
                required property var modelData
                device: modelData
                onToggle: page.toggle(modelData)
            }
        }
    }

    SectionHeading {
        visible: Bluetooth.enabled && Bluetooth.blockedDevices.length > 0
        text: qsTr("Blocked Devices")
    }
    Box {
        visible: Bluetooth.enabled && Bluetooth.blockedDevices.length > 0
        Repeater {
            model: Bluetooth.blockedDevices
            FormRow {
                id: blockedRow
                required property var modelData
                label: modelData.name || modelData.address
                PushButton {
                    objectName: "btUnblockBtn_" + blockedRow.modelData.address
                    text: qsTr("Unblock")
                    onClicked: Bluetooth.unblockDevice(blockedRow.modelData.address)
                }
            }
        }
    }

    // A paired device's sheet: its name (typed over, it's renamed), what it
    // is and its version; forget it, connect or disconnect it.
    Sheet {
        id: deviceSheet
        objectName: "btDeviceInfoSheet"
        property var device: ({})
        settings: page.settings
        onAccepted: close()

        Box {
            width: parent.width
            BluetoothDeviceNameRow {
                objectName: "btDeviceNameRow"
                width: parent.width
                embedded: true
                dark: Look.dark
                deviceName: deviceSheet.device.name ?? ""
                onCommitted: (text) => {
                    if (deviceSheet.device.address && text.trim() !== "")
                        Bluetooth.rename(deviceSheet.device.address, text.trim());
                }
            }
        }
        Box {
            width: parent.width
            FormRow {
                label: qsTr("Device Type")
                value: ({
                    headphones: qsTr("Headphones"), speaker: qsTr("Speaker"), gamepad: qsTr("Gamepad"),
                    keyboard: qsTr("Keyboard"), mouse: qsTr("Mouse"), phone: qsTr("Phone"),
                    computer: qsTr("Computer"), watch: qsTr("Watch"),
                })[deviceSheet.device.kind] ?? qsTr("Device")
            }
            FormRow {
                visible: (deviceSheet.device.battery ?? -1) >= 0
                label: qsTr("Battery")
                value: (deviceSheet.device.battery ?? 0) + "%"
            }
            FormRow {
                visible: (deviceSheet.device.version ?? "") !== ""
                label: qsTr("Version")
                value: deviceSheet.device.version ?? ""
            }
        }

        leading: [
            PushButton {
                text: qsTr("Forget This Device…")
                onClicked: {
                    forgetSheet.device = deviceSheet.device;
                    deviceSheet.close();
                    forgetSheet.open = true;
                }
            },
            PushButton {
                readonly property bool connected: (Bluetooth.devices.find(d => d.address === deviceSheet.device.address) ?? {}).connected ?? false
                text: connected ? qsTr("Disconnect") : qsTr("Connect")
                onClicked: connected ? Bluetooth.disconnectDevice(deviceSheet.device.address)
                    : Bluetooth.connectDevice(deviceSheet.device.address)
            }
        ]
        trailing: PushButton {
            text: qsTr("Done")
            primary: true
            onClicked: deviceSheet.close()
        }
    }
    // Forgetting asks first: the device has to be paired again to be used.
    Sheet {
        id: forgetSheet
        property var device: ({})
        settings: page.settings
        sheetWidth: 400
        onAccepted: {
            Bluetooth.forget(device.address);
            close();
        }

        Label {
            width: parent.width
            text: qsTr("Forget “%1”?").arg(forgetSheet.device.name ?? "")
            style: Theme.text.headline
            wrapMode: Text.Wrap
        }
        Label {
            width: parent.width
            text: qsTr("You'll need to pair it again to use it with this computer.")
            color: Theme.color.label.secondary
            wrapMode: Text.Wrap
        }

        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: forgetSheet.close()
            },
            PushButton {
                text: qsTr("Forget Device")
                primary: true
                onClicked: forgetSheet.accepted()
            }
        ]
    }

    Sheet {
        id: hwOffSheet
        objectName: "btHwOffSheetHost"
        settings: page.settings
        sheetWidth: 481
        chromeless: true
        onAccepted: btHwOffDialog.turnOnRequested()
        BluetoothHardwareOffSheet {
            id: btHwOffDialog
            objectName: "btHwOffDialog"
            hostedInSheet: true
            dark: Look.dark
            onLeaveOffRequested: hwOffSheet.close()
            onTurnOnRequested: {
                hwOffSheet.close();
                Bluetooth.setEnabled(true);
            }
        }
    }

    Sheet {
        id: noHwSheet
        objectName: "btNoHwSheetHost"
        settings: page.settings
        sheetWidth: 420
        chromeless: true
        onAccepted: noHwSheet.close()
        BluetoothNoHardwareSheet {
            objectName: "btNoHwDialog"
            hostedInSheet: true
            dark: Look.dark
            onQuitRequested: noHwSheet.close()
        }
    }

    // BlueZ Agent pairing prompts (KeyboardDisplay capability — one sheet per BlueZ request):
    // RequestPasskey / RequestPinCode -> BluetoothPasskeyEntrySheet
    // RequestConfirmation -> BluetoothNumericCompareSheet
    // RequestAuthorization -> BluetoothJustWorksSheet
    // DisplayPasskey / DisplayPinCode -> BluetoothPasskeyPairSheet ("type this code on the keyboard")
    Connections {
        target: Bluetooth
        function onFailed(address, name) {
            const detail = String(Bluetooth.lastError || "").trim();
            if (detail !== "") {
                page.errorText = detail;
                return;
            }
            const label = String(name || address || "").trim();
            page.errorText = label !== ""
                ? qsTr("Couldn’t connect to “%1”. Make sure it is turned on and in range.").arg(label)
                : qsTr("Couldn’t connect to the Bluetooth device. Make sure it is turned on and in range.");
        }
        function onPairingRequestChanged() {
            const req = Bluetooth.pairingRequest || {};
            const kind = req.kind || "";
            passkeyDialog.passkey = "";
            passkeySheet.open = (kind === "passkey" || kind === "pinCode");
            if (passkeySheet.open)
                passkeyDialog.focusInput();
            numericDialog.ignoreDevice = false;
            numericCompareSheet.open = (kind === "confirm");
            justWorksDialog.ignoreDevice = false;
            justWorksSheet.open = (kind === "justWorks");
            displayPasskeySheet.open = (kind === "displayPasskey" || kind === "displayPin");
        }
    }

    Sheet {
        id: passkeySheet
        objectName: "btPasskeySheetHost"
        settings: page.settings
        sheetWidth: 442
        chromeless: true
        property bool handled: false
        onOpenChanged: {
            if (open) {
                handled = false;
            } else if (!handled) {
                const k = Bluetooth.pairingRequest?.kind ?? "";
                if (k === "passkey" || k === "pinCode")
                    Bluetooth.cancelPairing();
            }
        }
        onAccepted: passkeyDialog.submit()
        BluetoothPasskeyEntrySheet {
            id: passkeyDialog
            objectName: "btPasskeyDialog"
            hostedInSheet: true
            dark: Look.dark
            deviceName: Bluetooth.pairingRequest?.name ?? ""
            onCancelClicked: {
                passkeySheet.handled = true;
                Bluetooth.cancelPairing();
                passkeySheet.close();
            }
            onContinueClicked: (key) => {
                passkeySheet.handled = true;
                Bluetooth.submitPairingPasskey(key);
                passkeySheet.close();
            }
        }
    }

    Sheet {
        id: numericCompareSheet
        objectName: "btNumericCompareSheetHost"
        settings: page.settings
        sheetWidth: 515
        chromeless: true
        property bool handled: false
        onOpenChanged: {
            if (open) {
                handled = false;
            } else if (!handled && (Bluetooth.pairingRequest?.kind ?? "") === "confirm") {
                Bluetooth.confirmPairing(false, numericDialog.ignoreDevice);
            }
        }
        onAccepted: numericDialog.connected()
        BluetoothNumericCompareSheet {
            id: numericDialog
            objectName: "btNumericCompareDialog"
            hostedInSheet: true
            dark: Look.dark
            deviceName: Bluetooth.pairingRequest?.name ?? ""
            verificationCode: Bluetooth.pairingRequest?.passkey ?? ""
            onCancelled: {
                numericCompareSheet.handled = true;
                Bluetooth.confirmPairing(false, numericDialog.ignoreDevice);
                numericCompareSheet.close();
            }
            onConnected: {
                numericCompareSheet.handled = true;
                Bluetooth.confirmPairing(true, false);
                numericCompareSheet.close();
            }
        }
    }

    Sheet {
        id: justWorksSheet
        objectName: "btJustWorksSheetHost"
        settings: page.settings
        sheetWidth: 497
        chromeless: true
        property bool handled: false
        onOpenChanged: {
            if (open) {
                handled = false;
            } else if (!handled && (Bluetooth.pairingRequest?.kind ?? "") === "justWorks") {
                Bluetooth.confirmPairing(false, justWorksDialog.ignoreDevice);
            }
        }
        onAccepted: justWorksDialog.connected()
        BluetoothJustWorksSheet {
            id: justWorksDialog
            objectName: "btJustWorksDialog"
            hostedInSheet: true
            dark: Look.dark
            deviceName: Bluetooth.pairingRequest?.name ?? ""
            onCancelled: {
                justWorksSheet.handled = true;
                Bluetooth.confirmPairing(false, justWorksDialog.ignoreDevice);
                justWorksSheet.close();
            }
            onConnected: {
                justWorksSheet.handled = true;
                Bluetooth.confirmPairing(true, false);
                justWorksSheet.close();
            }
        }
    }

    Sheet {
        id: displayPasskeySheet
        objectName: "btDisplayPasskeySheetHost"
        settings: page.settings
        sheetWidth: 515
        chromeless: true
        acceptOnReturn: false
        property bool handled: false
        onOpenChanged: {
            if (open) {
                handled = false;
            } else if (!handled) {
                const k = Bluetooth.pairingRequest?.kind ?? "";
                if (k === "displayPasskey" || k === "displayPin")
                    Bluetooth.cancelPairing();
            }
        }
        BluetoothPasskeyPairSheet {
            id: displayPasskeyDialog
            objectName: "btDisplayPasskeyDialog"
            hostedInSheet: true
            dark: Look.dark
            headingText: qsTr("Pair with “%1”").arg(Bluetooth.pairingRequest?.name ?? "")
            explanationText: qsTr("Type this code on “%1”, then press Return to complete pairing.").arg(Bluetooth.pairingRequest?.name ?? qsTr("the device"))
            passkeyText: Bluetooth.pairingRequest?.passkey ?? ""
            enteredDigits: Bluetooth.pairingRequest?.entered ?? -1
            onCancelClicked: {
                displayPasskeySheet.handled = true;
                Bluetooth.cancelPairing();
                displayPasskeySheet.close();
            }
        }
    }
}

import QtQuick
import Ambrosia
import Settings

// Wi-Fi, as System Settings lays it out: the pane's own box (its icon,
// name, what it does and its switch) with the network in use under it;
// then the known networks in range and the others, each with its lock and
// signal, a Connect button where pointed; Details… on the one in use and a
// known one's ⋯ menu open its settings (DetailsSheet), an other one's ⋯
// the private address to join it with (WiFiPrivateSheet); Other… adds a
// network by name (WiFiOtherSheet), Advanced… lists every one saved
// (WiFiAdvancedSheet). All of it NetworkManager's (src/wifi.cpp). Left out:
// Personal Hotspots and asking to join hotspots (an iPhone's), asking to
// join networks (NetworkManager never asks), the help button and its Learn
// More.
Page {
    id: page

    Component.onCompleted: WiFi.watching = Qt.binding(() => page.visible && WiFi.enabled)
    Component.onDestruction: WiFi.watching = false

    function connect(network) {
        WiFi.join(network.ssid);
    }

    Box {
        Item {
            width: parent.width
            height: 65.5
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 12
                size: 26
                glyph: "wifi"
                tint: "blue"
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: wifiMainSwitch.left
                anchors.rightMargin: 12
                horizontalAlignment: Text.AlignLeft
                y: 10
                text: qsTr("Wi‑Fi")
                font.weight: 600
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: wifiMainSwitch.left
                anchors.rightMargin: 12
                horizontalAlignment: Text.AlignLeft
                y: 28
                wrapMode: Text.WordWrap
                lineHeightMode: Text.FixedHeight
                lineHeight: 14
                style: Theme.text.caption
                color: Theme.color.label.secondary
                text: qsTr("Set up Wi‑Fi to wirelessly connect your computer to the internet. Turn on Wi‑Fi, then choose a network to join.")
            }
            Switch {
                id: wifiMainSwitch
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 9
                large: true
                enabled: !WiFi.blocked
                checked: WiFi.enabled
                onToggled: WiFi.setEnabled(!WiFi.enabled)
                Accessible.name: qsTr("Wi‑Fi")
            }
        }
        // The network in use, laid from the top.
        Item {
            width: parent.width
            height: 54
            visible: WiFi.enabled && WiFi.current.ssid !== undefined
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: wifiSignal.left
                anchors.rightMargin: 8
                y: 10
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: WiFi.current.ssid ?? ""
            }
            Rectangle {
                id: wifiStatusDot
                anchors.left: parent.left
                anchors.leftMargin: 12.5
                y: 31
                width: 10
                height: 10
                radius: 5
                color: WiFi.current.state === "connected" ? Look.connected : Theme.color.label.tertiary
            }
            Label {
                id: wifiStatusText
                anchors.left: wifiStatusDot.right
                anchors.leftMargin: 6
                y: 28
                color: Theme.color.label.secondary
                text: WiFi.current.state === "connected" ? qsTr("Connected") : qsTr("Connecting…")
            }
            PushButton {
                objectName: "wifiWeakSecurityBtn"
                visible: WiFi.current.ssid !== undefined && !(WiFi.current.secure ?? true)
                anchors.left: wifiStatusText.right
                anchors.leftMargin: 10
                y: 25
                text: qsTr("Weak Security")
                onClicked: wifiNoticeSheet.open = true
            }
            NetworkSignal {
                id: wifiSignal
                anchors.left: parent.left
                anchors.leftMargin: 318
                y: 15
                pitch: 25
                secure: WiFi.current.secure ?? false
                bars: WiFi.current.bars ?? 3
            }
            PushButton {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 10
                width: 76
                text: qsTr("Details…")
                onClicked: detailsSheet.show(WiFi.current.uuid)
            }
        }
    }

    SectionHeading {
        visible: knownBox.visible
        text: WiFi.known.length === 1 ? qsTr("Known Network") : qsTr("Known Networks")
    }
    Box {
        id: knownBox
        visible: WiFi.enabled && WiFi.known.length > 0
        Repeater {
            model: WiFi.known
            NetworkRow {
                required property var modelData
                network: modelData
                known: true
                onConnect: page.connect(modelData)
                onMore: (button) => {
                    knownMenu.network = modelData;
                    knownMenu.autoJoin = WiFi.details(modelData.uuid).autoJoin ?? false;
                    knownMenu.openUnder(button);
                }
            }
        }
    }

    SectionHeading {
        visible: WiFi.enabled
        text: qsTr("Other Networks")
        Spinner {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.bottom: parent.bottom
            running: WiFi.scanning
        }
    }
    Box {
        visible: WiFi.enabled && WiFi.others.length > 0
        Repeater {
            model: WiFi.others
            NetworkRow {
                required property var modelData
                network: modelData
                onConnect: page.connect(modelData)
                onMore: privateSheet.show(modelData.ssid)
            }
        }
    }
    Item {
        width: Look.boxWidth
        height: Look.popupHeight
        visible: WiFi.enabled
        PushButton {
            anchors.right: parent.right
            text: qsTr("Other…")
            onClicked: otherSheet.show()
        }
    }
    // 20 under what's above, as the page's foot.
    Item {
        width: Look.boxWidth
        height: Look.popupHeight + Look.boxGap
        visible: WiFi.available
        PushButton {
            anchors.right: parent.right
            y: Look.boxGap
            text: qsTr("Advanced…")
            onClicked: advancedSheet.show()
        }
    }

    // A known network's ⋯: Auto-Join, Copy Password, Network Settings…
    // (its Details… sheet) and Forget This Network….
    PopupMenu {
        id: knownMenu
        property var network: ({})
        property bool autoJoin
        items: [
            { text: qsTr("Auto-Join"), value: "autoJoin" },
            {},
            { text: qsTr("Copy Password"), value: "copy", enabled: knownMenu.network.secure ?? false },
            { text: qsTr("Network Settings…"), value: "settings" },
            {},
            { text: qsTr("Forget This Network…"), value: "forget" },
        ]
        current: autoJoin ? "autoJoin" : undefined
        onChosen: (value) => {
            if (value === "autoJoin")
                WiFi.applyDetails(network.uuid, { autoJoin: !autoJoin });
            else if (value === "copy")
                WiFi.copyPassword(network.uuid);
            else if (value === "settings")
                detailsSheet.show(network.uuid);
            else
                page.askForget(network.uuid, network.ssid);
        }
    }

    function askForget(uuid, ssid) {
        forgetSheet.uuid = uuid;
        forgetSheet.ssid = ssid;
        forgetSheet.open = true;
    }

    WiFiPrivateSheet {
        id: privateSheet
        settings: page.settings
    }
    WiFiOtherSheet {
        id: otherSheet
        settings: page.settings
    }
    WiFiAdvancedSheet {
        id: advancedSheet
        settings: page.settings
        onForget: (uuid, ssid) => page.askForget(uuid, ssid)
    }
    DetailsSheet {
        id: detailsSheet
        settings: page.settings
        onForget: (uuid, ssid) => page.askForget(uuid, ssid)
    }
    // Forgetting asks first: the password has to be typed again to join.
    Sheet {
        id: forgetSheet
        property string uuid
        property string ssid
        settings: page.settings
        sheetWidth: 400
        onAccepted: {
            WiFi.forget(uuid);
            close();
        }

        Label {
            width: parent.width
            text: qsTr("Forget “%1”?").arg(forgetSheet.ssid)
            style: Theme.text.headline
            wrapMode: Text.Wrap
        }
        Label {
            width: parent.width
            text: qsTr("This computer will no longer join this Wi‑Fi network on its own.")
            color: Theme.color.label.secondary
            wrapMode: Text.Wrap
        }

        trailing: [
            PushButton {
                id: cancelButton
                text: qsTr("Cancel")
                onClicked: forgetSheet.close()
            },
            PushButton {
                text: qsTr("Forget")
                minimumWidth: cancelButton.implicitWidth
                primary: true
                onClicked: forgetSheet.accepted()
            }
        ]
    }

    Connections {
        target: WiFi
        function onJoinFailed(ssid, needsPassword) {
            if (otherSheet.open)
                return;
            if (needsPassword) {
                wifiPasswordSheet.targetSsid = ssid;
                wifiPasswordSheet.replacing = (wifiPasswordSheet.pendingReplaceSsid === ssid);
                wifiPasswordSheet.enterprise = WiFi.isEnterpriseNetwork(ssid);
                wifiPasswordSheet.submitted = false;
                wifiPasswordSheet.open = true;
            } else {
                wifiPasswordSheet.pendingReplaceSsid = "";
                wifiErrorSheet.failedSsid = ssid;
                wifiErrorSheet.open = true;
            }
        }
        function onCurrentChanged() {
            if (wifiPasswordSheet.pendingReplaceSsid !== ""
                && WiFi.current.ssid === wifiPasswordSheet.pendingReplaceSsid
                && WiFi.current.state === "connected") {
                wifiPasswordSheet.pendingReplaceSsid = "";
            }
        }
        function onSecurityMismatch(ssid, savedSec, curSec, isDowngrade) {
            wifiMismatchSheet.mismatchSsid = ssid;
            wifiMismatchSheet.savedSecurity = savedSec;
            wifiMismatchSheet.currentSecurity = curSec;
            wifiMismatchSheet.isDowngrade = Boolean(isDowngrade);
            wifiMismatchSheet.open = true;
        }
    }

    Sheet {
        id: wifiPasswordSheet
        objectName: "wifiPasswordSheetHost"
        property string targetSsid: ""
        property string pendingReplaceSsid: ""
        property bool replacing: false
        property bool enterprise: false
        property bool submitted: false
        property bool showPassword: false
        readonly property bool ready: wifiPwdField.text.length > 0 && (!enterprise || wifiUserField.text.trim().length > 0)
        settings: page.settings
        sheetWidth: 400
        onOpenChanged: {
            if (open) {
                wifiUserField.text = "";
                wifiPwdField.text = "";
                showPassword = false;
                submitted = false;
                (enterprise ? wifiUserField : wifiPwdField).forceActiveFocus();
            } else {
                wifiUserField.text = "";
                wifiPwdField.text = "";
                showPassword = false;
                if (!submitted)
                    pendingReplaceSsid = "";
            }
        }
        onAccepted: {
            if (!ready)
                return;
            const ssid = targetSsid;
            const pwd = wifiPwdField.text;
            const usr = enterprise ? wifiUserField.text.trim() : "";
            const isReplace = replacing;
            submitted = true;
            close();
            if (isReplace)
                WiFi.replaceAndJoin(ssid, pwd, usr);
            else
                WiFi.join(ssid, pwd, usr);
        }
        Label {
            width: parent.width
            text: wifiPasswordSheet.enterprise
                ? qsTr("Enter the username and password for “%1”.").arg(wifiPasswordSheet.targetSsid)
                : qsTr("Enter the password for “%1”.").arg(wifiPasswordSheet.targetSsid)
            style: Theme.text.headline
            wrapMode: Text.Wrap
        }
        Box {
            width: parent.width
            FormRow {
                visible: wifiPasswordSheet.enterprise
                height: 36
                label: qsTr("Username")
                NameField {
                    id: wifiUserField
                    objectName: "wifiUserField"
                    width: 248
                    ring: false
                    KeyNavigation.tab: wifiPwdField
                    Accessible.name: qsTr("Username")
                }
            }
            FormRow {
                height: 36
                label: qsTr("Password")
                NameField {
                    id: wifiPwdField
                    objectName: "wifiPwdField"
                    width: 248
                    ring: false
                    KeyNavigation.backtab: wifiPasswordSheet.enterprise ? wifiUserField : null
                    echoMode: wifiPasswordSheet.showPassword ? TextInput.Normal : TextInput.Password
                    Accessible.passwordEdit: echoMode === TextInput.Password
                    passwordCharacter: "•"
                    Accessible.name: qsTr("Password")
                }
            }
            FormRow {
                height: 36
                label: qsTr("Show password")
                Switch {
                    checked: wifiPasswordSheet.showPassword
                    onToggled: wifiPasswordSheet.showPassword = !wifiPasswordSheet.showPassword
                }
            }
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: {
                    wifiPasswordSheet.pendingReplaceSsid = "";
                    wifiPasswordSheet.close();
                }
            },
            PushButton {
                text: qsTr("Join")
                primary: true
                enabled: wifiPasswordSheet.ready
                onClicked: wifiPasswordSheet.accepted()
            }
        ]
    }

    Sheet {
        id: wifiErrorSheet
        objectName: "wifiErrorSheetHost"
        property string failedSsid: ""
        settings: page.settings
        sheetWidth: 450
        chromeless: true
        onAccepted: wifiErrorDialog.runDiagnosticsClicked()
        WifiErrorDiagnosticsSheet {
            id: wifiErrorDialog
            objectName: "wifiErrorDialog"
            hostedInSheet: true
            dark: Look.dark
            titleText: qsTr("Could not join “%1”.").arg(wifiErrorSheet.failedSsid)
            descriptionText: qsTr("The Wi-Fi network couldn’t be joined. Check that it is in range and try again.")
            onCancelRequested: wifiErrorSheet.close()
            onRunDiagnosticsClicked: {
                const target = wifiErrorSheet.failedSsid;
                wifiErrorSheet.close();
                WiFi.scan();
                if (target !== "")
                    WiFi.join(target);
            }
        }
    }

    Sheet {
        id: wifiNoticeSheet
        objectName: "wifiNoticeSheetHost"
        settings: page.settings
        sheetWidth: 450
        chromeless: true
        onAccepted: close()
        WifiInfoNoticeSheet {
            id: wifiNoticeDialog
            objectName: "wifiNoticeDialog"
            matchNib: false
            hostedInSheet: true
            dark: Look.dark
            titleText: qsTr("Weak Security on “%1”").arg(WiFi.current.ssid ?? "")
            descriptionText: qsTr("This Wi-Fi network does not use encryption. Information sent over this network may be visible to others.")
            onOkClicked: wifiNoticeSheet.close()
        }
    }

    Sheet {
        id: wifiMismatchSheet
        objectName: "wifiMismatchSheetHost"
        property string mismatchSsid: ""
        property string savedSecurity: ""
        property string currentSecurity: ""
        property bool isDowngrade: false
        settings: page.settings
        sheetWidth: 450
        chromeless: true
        // Never make Join the default Return action on a security downgrade
        // (e.g. WPA2/WPA3 -> Open, which may be a spoofed hotspot).
        acceptOnReturn: !isDowngrade
        onAccepted: if (!isDowngrade) wifiMismatchDialog.joinClicked()
        WifiSecurityMismatchSheet {
            id: wifiMismatchDialog
            objectName: "wifiMismatchDialog"
            matchNib: false
            hostedInSheet: true
            dark: Look.dark
            networkName: wifiMismatchSheet.mismatchSsid
            titleText: wifiMismatchSheet.isDowngrade
                ? qsTr("Security for “%1” has been downgraded.").arg(wifiMismatchSheet.mismatchSsid)
                : qsTr("The security settings for “%1” have changed.").arg(wifiMismatchSheet.mismatchSsid)
            descriptionText: wifiMismatchSheet.isDowngrade
                ? qsTr("This network previously required %1 and now uses %2. A sudden drop in encryption can indicate a fake hotspot. Join anyway?").arg(wifiMismatchSheet.savedSecurity, wifiMismatchSheet.currentSecurity)
                : qsTr("This network previously used %1 and now uses %2. Join anyway?").arg(wifiMismatchSheet.savedSecurity, wifiMismatchSheet.currentSecurity)
            onCancelClicked: wifiMismatchSheet.close()
            onJoinClicked: {
                const target = wifiMismatchSheet.mismatchSsid;
                wifiMismatchSheet.close();
                if (target !== "") {
                    wifiPasswordSheet.pendingReplaceSsid = target;
                    WiFi.replaceAndJoin(target);
                }
            }
        }
    }
}

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Ambrosia
import org.ambrosia.glass

// Install Ambrosia, as an assistant of ours: the live image's installer
// (`ambrosia install`, which /usr/local/bin/ambrosia-install runs there).
// It covers the first screen as the welcome does, the desktop blurred behind
// it, and asks one thing a page: the network when there is none, the disk,
// the account, the time zone; then says what it is about to erase, installs
// behind a bar that fills, and offers to restart. The script answers its
// questions (the disks, the networks, the time zones) and does the work;
// nothing here touches a disk. Return continues, Escape goes back, Tab moves
// between fields, the arrows choose in a list.
PanelWindow {
    id: installer

    // The screen this window was made for.
    required property ShellScreen home
    readonly property bool open: Popups.installerOpen
    readonly property string tool: "/usr/local/bin/ambrosia-install"
    readonly property QtObject size: Theme.size.welcome
    readonly property QtObject sizes: Theme.size.installer

    // intro, network, disk, account, zone, ready, installing, end.
    property string page: "intro"

    // What the script said there is.
    property var disks: []
    property var networks: []
    property bool hasWifi: true
    property var zones: []
    property bool online: false
    // The answers.
    property int disk: 0
    property string ssid: ""
    property string zone: "UTC"
    property bool accountTyped: false
    // Joining a network, and how the last try went.
    property bool joining: false
    property bool joinFailed: false
    // The install: how far, what it is doing, how it ended.
    property real fraction: 0
    property string doing: ""
    property bool failed: false

    readonly property var chosenDisk: disks[disk] ?? null
    readonly property var chosenNetwork: networks.find(network => network.ssid === ssid) ?? null
    readonly property bool accountOk: /^[a-z_][a-z0-9_-]{0,31}$/.test(account.text)
    readonly property bool passwordOk: password.text !== "" && !/[\r\n\0]/.test(password.text) && password.text === verify.text
    readonly property var shownZones: {
        const words = zoneSearch.text.trim().toLowerCase().replace(/ /g, "_");
        return words === "" ? zones : zones.filter(name => name.toLowerCase().includes(words));
    }
    // Whether Continue has somewhere to go from this page.
    readonly property bool ready: page === "network" ? online
        : page === "disk" ? chosenDisk !== null
        : page === "account" ? fullName.text.trim() !== "" && accountOk && passwordOk
        : page === "zone" ? zones.includes(zone)
        : page !== "installing"

    // "Mina Park" is mina; the computer is minas-ambrosia, as a Mac names itself.
    function shortName(name) {
        return String(name ?? "").trim().split(/\s+/)[0].toLowerCase().normalize("NFD").replace(/[^a-z0-9_-]/g, "").replace(/^[^a-z_]+/, "").slice(0, 32);
    }
    readonly property string hostname: {
        const slug = account.text.replace(/_/g, "-").replace(/^-+/, "");
        return slug !== "" ? slug + "s-ambrosia" : "ambrosia";
    }
    // lsblk's "476.9G" as a person writes it.
    function sizeWords(size) {
        return size.replace(/([KMGTP])$/, " $1B");
    }
    function city(name) {
        return name.split("/").pop().replace(/_/g, " ");
    }
    function region(name) {
        return name.includes("/") ? name.split("/").slice(0, -1).join(", ").replace(/_/g, " ") : "";
    }

    function next() {
        if (!ready) return;
        switch (page) {
        case "intro": page = online ? "disk" : "network"; break;
        case "network": page = "disk"; break;
        case "disk": page = "account"; break;
        case "account": page = "zone"; break;
        case "zone": page = "ready"; break;
        case "ready": install(); break;
        case "end":
            if (failed)
                Popups.installerOpen = false;
            else
                Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        }
    }
    function back() {
        switch (page) {
        case "network": page = "intro"; break;
        case "disk": page = "intro"; break;
        case "account": page = "disk"; break;
        case "zone": page = "account"; break;
        case "ready": page = "zone"; break;
        }
    }
    // Up and down in the list this page has, left and right among the disks.
    function move(by) {
        if (page === "network" && networks.length > 0) {
            const at = networks.findIndex(network => network.ssid === ssid);
            choose(networks[Math.max(0, Math.min(networks.length - 1, at + by))].ssid);
        } else if (page === "disk") {
            disk = Math.max(0, Math.min(disks.length - 1, disk + by));
        } else if (page === "zone" && shownZones.length > 0) {
            const at = shownZones.indexOf(zone);
            zone = shownZones[Math.max(0, Math.min(shownZones.length - 1, at + by))];
            zoneList.positionViewAtIndex(shownZones.indexOf(zone), ListView.Contain);
        }
    }
    function choose(name) {
        ssid = name;
        joinFailed = false;
        wifiPassword.text = "";
        Qt.callLater(focusPage);
    }
    function join() {
        if (joining || !chosenNetwork) return;
        const cleanSsid = String(ssid ?? "").replace(/[\r\n\0]/g, "");
        if (!cleanSsid) return;
        joining = true;
        joinFailed = false;
        joiner.command = [tool, "join", cleanSsid];
        joiner.running = true;
    }
    function install() {
        page = "installing";
        fraction = 0;
        doing = Tr.t("Getting ready…");
        failed = false;
        runner.running = true;
    }
    // The keyboard goes to the page's first field, or to the page itself.
    function focusPage() {
        if (page === "account")
            (fullName.text === "" ? fullName : password).forceActiveFocus();
        else if (page === "zone")
            zoneSearch.forceActiveFocus();
        else if (page === "network" && chosenNetwork?.secure && !online)
            wifiPassword.forceActiveFocus();
        else
            keys.forceActiveFocus();
    }

    onOpenChanged: {
        if (!open) {
            if (page !== "installing") {
                wifiPassword.text = "";
                password.text = "";
                verify.text = "";
            }
            return;
        }
        // Opened again mid-install or after a successful install, stay there;
        // after a failed install, reset cleanly so the user can retry.
        if (page !== "installing" && (page !== "end" || failed)) {
            failed = false;
            page = "intro";
        }
        if (!lister.running) lister.running = true;
        if (!checker.running) checker.running = true;
        if (!zoner.running) zoner.running = true;
        if (!guesser.running) guesser.running = true;
        focusPage();
    }
    onPageChanged: {
        if (page === "network" && !scanner.running) scanner.running = true;
        if (page === "zone") Qt.callLater(() => zoneList.positionViewAtIndex(Math.max(0, shownZones.indexOf(zone)), ListView.Center));
        Qt.callLater(focusPage);
    }
    onOnlineChanged: if (online && page === "network") Qt.callLater(next)
    // A search that leaves the chosen zone out chooses its first find.
    onShownZonesChanged: if (page === "zone" && shownZones.length > 0 && !shownZones.includes(zone)) zone = shownZones[0]

    // The disks Ambrosia can go on.
    Process {
        id: lister
        command: [installer.tool, "disks"]
        stdout: StdioCollector {
            onStreamFinished: {
                installer.disks = text.split("\n").filter(line => line !== "").map(line => {
                    const [name, size, model] = line.split("\t");
                    return { name: name, size: size ?? "", model: (model ?? "Disk").trim() };
                });
                installer.disk = Math.min(installer.disk, Math.max(0, installer.disks.length - 1));
            }
        }
    }
    // The internet: asked at once and, while the network page waits for it, again and again.
    Process {
        id: checker
        command: [installer.tool, "online"]
        onExited: (code, status) => installer.online = code === 0
    }
    Timer {
        interval: 4000
        repeat: true
        running: installer.open && installer.page === "network" && !installer.online
        onTriggered: { if (!checker.running) checker.running = true; }
    }
    // The Wi-Fi networks in reach, looked for again while the page is up.
    Process {
        id: scanner
        command: [installer.tool, "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                installer.networks = text.split("\n").filter(line => line !== "").map(line => {
                    const [name, signal, security] = line.split("\t");
                    return { ssid: name, signal: Number(signal ?? 0), secure: (security ?? "") !== "" && security !== "--" };
                });
            }
        }
        onExited: (code, status) => installer.hasWifi = code === 0 || installer.networks.length > 0
    }
    Timer {
        interval: 15000
        repeat: true
        running: installer.open && installer.page === "network" && !installer.online && !installer.joining
        onTriggered: { if (!scanner.running) scanner.running = true; }
    }
    Process {
        id: joiner
        stdinEnabled: true
        onStarted: write(String(wifiPassword.text ?? "").replace(/[\r\n\0]/g, "") + "\n")
        onExited: (code, status) => {
            installer.joining = false;
            installer.joinFailed = code !== 0;
            if (code === 0) {
                wifiPassword.text = "";
                checker.running = true;
            } else {
                Qt.callLater(installer.focusPage);
            }
        }
    }
    Process {
        id: zoner
        command: [installer.tool, "timezones"]
        stdout: StdioCollector {
            onStreamFinished: installer.zones = text.split("\n").filter(line => line !== "")
        }
    }
    // Where this computer seems to be, until a zone is chosen by hand.
    Process {
        id: guesser
        command: [installer.tool, "timezone"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "" && installer.page !== "zone" && installer.page !== "ready") installer.zone = text.trim()
        }
    }
    // The install itself: the answers go in, lines of progress come out.
    Process {
        id: runner
        command: [installer.tool, "run"]
        stdinEnabled: true
        onStarted: {
            const clean = s => String(s ?? "").replace(/[\r\n\0]+/g, " ").trim();
            const pw = String(password.text ?? "").replace(/[\r\n\0]/g, "");
            write(`disk=${clean(installer.chosenDisk?.name)}\nfullname=${clean(fullName.text)}\nuser=${clean(account.text)}\n`
                + `hostname=${clean(installer.hostname)}\ntimezone=${clean(installer.zone)}\npassword=${pw}\nstart\n`);
            password.text = "";
            verify.text = "";
        }
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("progress ")) {
                    const words = line.split(" ");
                    const f = Number(words[1]);
                    if (Number.isFinite(f))
                        installer.fraction = Math.max(installer.fraction, Math.min(1, Math.max(0, f)));
                    installer.doing = words.slice(2).join(" ");
                }
            }
        }
        onExited: (code, status) => {
            installer.failed = code !== 0;
            if (!installer.failed) installer.fraction = 1;
            installer.page = "end";
        }
    }

    screen: home
    visible: (open || veil.opacity > 0) && shown
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ambrosia-installer"
    WlrLayershell.keyboardFocus: open && asking ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: Region { item: veil }

    // KWin hands a layer surface the keyboard when it starts to ask for it,
    // not for as long as it asks: a window that opens while this is up
    // takes the keyboard away. So when it goes, this stops asking for a
    // moment and asks again. Quickshell sends what a window asks for with
    // the window's next frame, so each change has to draw one (`redrawn`).
    // Should that not bring it back (no frame went out: seen with the
    // screen dimmed), the window is put up afresh, which always does.
    property bool asking: true
    property bool shown: true
    readonly property bool hasKeyboard: veil.Window.active
    onHasKeyboardChanged: {
        if (open && asking && shown && !hasKeyboard) {
            asking = false;
            askAgain.start();
        }
    }
    Timer {
        id: askAgain
        interval: 80
        onTriggered: {
            installer.asking = true;
            afresh.start();
        }
    }
    Timer {
        id: afresh
        interval: 300
        onTriggered: {
            if (!installer.open || installer.hasKeyboard) return;
            installer.shown = false;
            Qt.callLater(() => installer.shown = true);
        }
    }

    // The desktop behind, blurred by the compositor and quietened.
    Rectangle {
        id: veil
        anchors.fill: parent
        color: Theme.reduceTransparency
            ? (Theme.dark ? "#1c1b1a" : "#e6e6e8")
            : Theme.color.material.thin.tint
        opacity: installer.open ? 1 : 0

        GlassPane { anchors.fill: parent; visible: !Theme.reduceTransparency; material: "thin" }
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

        // Something that changes with `asking`, so that a frame is drawn.
        Rectangle {
            id: redrawn
            width: 1
            height: 1
            color: installer.asking ? "#01000000" : "#02000000"
        }

        // Nothing under it takes a click while it is up.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
            onPressed: installer.focusPage()
        }

        // A page with no field has the keyboard here; a field passes on
        // what it has no use for (Keys.forwardTo).
        Item {
            id: keys
            anchors.fill: parent
            focus: installer.open
            Keys.onPressed: event => {
                switch (event.key) {
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    if (installer.page === "network" && !installer.online)
                        installer.join();
                    else
                        installer.next();
                    break;
                case Qt.Key_Escape: installer.back(); break;
                case Qt.Key_Up: installer.move(-1); break;
                case Qt.Key_Down: installer.move(1); break;
                case Qt.Key_Left: if (installer.page === "disk") installer.move(-1); break;
                case Qt.Key_Right: if (installer.page === "disk") installer.move(1); break;
                default: return;
                }
                event.accepted = true;
            }
        }

        Item {
            id: panel
            LayoutMirroring.enabled: Tr.isRtl
            LayoutMirroring.childrenInherit: true
            anchors.centerIn: parent
            width: installer.size.width
            height: installer.size.height
            scale: (installer.open || Settings.reduceMotion) ? 1 : 0.96
            Behavior on scale { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.OutCubic } }

            Glass {
                anchors.fill: parent
                material: "clear"
                radius: 26
                tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.72) : Qt.rgba(1, 1, 1, 0.80)
                rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(1, 1, 1, 0.88)
                edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(0, 0, 0, 0.14)
                shadow: Theme.color.shadow.window
                ring: true
            }

            // Install Ambrosia.
            Page {
                name: "intro"
                centered: true
                mark: "scoop"
                title: Tr.t("Install Ambrosia")
                text: Tr.t("Ambrosia will be installed on this computer. You’ll choose a disk and set up your account; the rest is automatic.")
            }

            // The network, when there is none.
            Page {
                name: "network"
                title: Tr.t("Connect to the Internet")
                text: installer.online ? Tr.t("This computer is connected.")
                    : installer.hasWifi ? Tr.t("Ambrosia is downloaded as it installs. Choose your Wi-Fi network, or plug in a network cable.")
                    : Tr.t("Ambrosia is downloaded as it installs. Plug in a network cable; this computer has no Wi-Fi to join with.")

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: installer.sizes.list
                    height: installer.sizes.row * 5
                    radius: 10
                    color: Theme.dark ? "#181818" : "#ffffff"
                    border.width: 1
                    border.color: Theme.dark ? "#313030" : "#eeeeee"
                    visible: installer.hasWifi
                    clip: true

                    ListView {
                        anchors { fill: parent; margins: 1 }
                        model: installer.networks
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: Choice {
                            required property var modelData
                            width: ListView.view.width
                            chosen: installer.ssid === modelData.ssid
                            text: modelData.ssid
                            glyph: modelData.secure ? "lock" : ""
                            trailing: "wifi"
                            onPicked: installer.choose(modelData.ssid)
                        }
                    }
                    Label {
                        anchors.centerIn: parent
                        visible: installer.networks.length === 0
                        text: Tr.t("Looking for networks…")
                        color: Theme.color.label.secondary
                    }
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.space.s2
                    visible: installer.hasWifi && installer.chosenNetwork !== null && !installer.online

                    Field {
                        id: wifiPassword
                        width: installer.sizes.list - joinButton.width - parent.spacing
                        visible: installer.chosenNetwork?.secure ?? false
                        secret: true
                        placeholder: installer.joinFailed ? Tr.t("That didn’t work. Try the password again") : Tr.t("Password")
                        enabled: !installer.joining
                        onAccepted: installer.join()
                    }
                    PushButton {
                        id: joinButton
                        text: installer.joining ? Tr.t("Joining…") : Tr.t("Join")
                        enabled: !installer.joining
                        onClicked: installer.join()
                    }
                }
            }

            // Where it goes.
            Page {
                name: "disk"
                title: Tr.t("Choose a Disk")
                text: installer.disks.length > 0 ? Tr.t("Ambrosia takes the whole disk. Everything on the disk you choose will be erased.")
                    : Tr.t("There’s no disk here to install Ambrosia on.")

                Item { width: 1; height: Theme.space.s4 }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.space.s4

                    Repeater {
                        model: installer.disks.slice(0, 4)

                        Item {
                            id: drive
                            required property var modelData
                            required property int index
                            readonly property bool chosen: installer.disk === index

                            width: installer.sizes.disk
                            height: driveColumn.height + 2 * Theme.space.s3

                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.radius.card
                                color: drive.chosen ? Theme.accent.bg : "transparent"
                            }
                            Column {
                                id: driveColumn
                                y: Theme.space.s3
                                width: parent.width
                                spacing: Theme.space.s1

                                Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    name: "drive"
                                    size: installer.sizes.driveIcon
                                    color: drive.chosen ? Theme.accent.fg : Theme.color.label.primary
                                }
                                Label {
                                    width: parent.width - 2 * Theme.space.s2
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    text: drive.modelData.model
                                    color: drive.chosen ? Theme.accent.fg : Theme.color.label.primary
                                }
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: installer.sizeWords(drive.modelData.size)
                                    style: Theme.text.callout
                                    color: drive.chosen ? Theme.accent.fg : Theme.color.label.secondary
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: installer.disk = drive.index
                            }
                        }
                    }
                }
            }

            // Who it is for.
            Page {
                name: "account"
                title: Tr.t("Create Your Account")
                text: Tr.t("Your name and a password, to log in with and to change settings.")

                Item { width: 1; height: Theme.space.s2 }
                Asked {
                    label: Tr.t("Full name")
                    Field {
                        id: fullName
                        width: installer.sizes.field
                        KeyNavigation.tab: account
                        onAccepted: account.forceActiveFocus()
                        onTextChanged: if (!installer.accountTyped) account.text = installer.shortName(text)
                    }
                }
                Asked {
                    label: Tr.t("Account name")
                    hint: account.text !== "" && !installer.accountOk ? Tr.t("Lowercase letters, digits, - and _, starting with a letter.")
                        : Tr.t("The name of your home folder.")
                    Field {
                        id: account
                        width: installer.sizes.field
                        KeyNavigation.tab: password
                        KeyNavigation.backtab: fullName
                        onAccepted: password.forceActiveFocus()
                        onEdited: installer.accountTyped = text !== ""
                    }
                }
                Asked {
                    label: Tr.t("Password")
                    Field {
                        id: password
                        width: installer.sizes.field
                        secret: true
                        KeyNavigation.tab: verify
                        KeyNavigation.backtab: account
                        onAccepted: verify.forceActiveFocus()
                    }
                }
                Asked {
                    label: Tr.t("Verify")
                    hint: verify.text !== "" && password.text !== verify.text ? Tr.t("The passwords don’t match.") : ""
                    Field {
                        id: verify
                        width: installer.sizes.field
                        secret: true
                        KeyNavigation.tab: fullName
                        KeyNavigation.backtab: password
                        onAccepted: installer.next()
                    }
                }
            }

            // When it is.
            Page {
                name: "zone"
                title: Tr.t("Select Your Time Zone")
                text: Tr.t("The clock follows the city you choose.")

                Field {
                    id: zoneSearch
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: installer.sizes.list
                    placeholder: Tr.t("Search")
                    onAccepted: installer.next()
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: installer.sizes.list
                    height: installer.sizes.row * 6
                    radius: 10
                    color: Theme.dark ? "#181818" : "#ffffff"
                    border.width: 1
                    border.color: Theme.dark ? "#313030" : "#eeeeee"
                    clip: true

                    ListView {
                        id: zoneList
                        anchors { fill: parent; margins: 1 }
                        model: installer.shownZones
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: Choice {
                            required property string modelData
                            width: ListView.view.width
                            chosen: installer.zone === modelData
                            text: installer.city(modelData)
                            note: installer.region(modelData)
                            onPicked: installer.zone = modelData
                        }
                    }
                }
            }

            // What is about to happen, said once more.
            Page {
                name: "ready"
                centered: true
                mark: "drive"
                title: Tr.t("Ready to Install")
                text: Tr.fmt("“%1” (%2) will be erased, and Ambrosia installed on it for %3.\nThis can’t be undone.",
                    installer.chosenDisk?.model ?? "",
                    installer.sizeWords(installer.chosenDisk?.size ?? ""),
                    fullName.text.trim())
            }

            Page {
                name: "installing"
                centered: true
                mark: "scoop"
                title: Tr.t("Installing Ambrosia")
                text: installer.doing

                Item { width: 1; height: Theme.space.s2 }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: installer.sizes.bar
                    height: installer.sizes.barHeight
                    radius: height / 2
                    color: Theme.color.fill.secondary

                    Rectangle {
                        width: Math.max(parent.height, parent.width * installer.fraction)
                        height: parent.height
                        radius: height / 2
                        color: Theme.accent.bg
                        Behavior on width { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.slow; easing.type: Easing.OutCubic } }
                    }
                }
            }

            Page {
                name: "end"
                centered: true
                mark: installer.failed ? "warning" : "check"
                title: installer.failed ? Tr.t("The Installation Couldn’t Finish") : Tr.t("Ambrosia Is Installed")
                text: installer.failed ? Tr.t("The disk may already have been erased. What went wrong is written in /tmp/ambrosia-install.log.")
                    : Tr.t("Restart to start using it, and remove the USB drive when the screen goes dark.")
            }

            PushButton {
                anchors { left: parent.left; bottom: parent.bottom; margins: Theme.space.s6 }
                visible: installer.page !== "installing"
                text: installer.page === "intro" ? Tr.t("Quit")
                    : installer.page !== "end" ? Tr.t("Back")
                    : installer.failed ? Tr.t("Show Log") : Tr.t("Later")
                onClicked: {
                    if (installer.page === "intro" || (installer.page === "end" && !installer.failed))
                        Popups.installerOpen = false;
                    else if (installer.page === "end")
                        Session.open("/tmp/ambrosia-install.log");
                    else
                        installer.back();
                }
            }
            PushButton {
                anchors { right: parent.right; bottom: parent.bottom; margins: Theme.space.s6 }
                visible: installer.page !== "installing"
                text: installer.page === "ready" ? Tr.t("Erase and Install")
                    : installer.page !== "end" ? Tr.t("Continue")
                    : installer.failed ? Tr.t("Close") : Tr.t("Restart")
                primary: true
                enabled: installer.ready
                onClicked: installer.next()
            }
        }
    }

    // One page: its title and a line under it, then what it asks. A
    // centered page (one with nothing to fill in) carries a mark and sits
    // in the panel's middle.
    component Page: Column {
        property string name
        property string title
        property string text
        property string mark
        property bool centered

        default property alias asked: body.data

        x: installer.size.padding
        y: centered ? Math.round((panel.height - height) / 2) - Theme.space.s6 : installer.size.padding
        width: panel.width - 2 * installer.size.padding
        spacing: Theme.space.s2
        opacity: installer.page === name ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Settings.reduceMotion ? 0 : Theme.fade.base } }

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: mark !== ""
            name: mark
            size: installer.size.mark
            color: Theme.color.label.primary
        }
        Item { width: 1; height: Theme.space.s2; visible: mark !== "" }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: title
            style: Theme.text.largeTitle
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: parent.text
            color: Theme.color.label.secondary
        }
        Item { width: 1; height: Theme.space.s4 }
        Column {
            id: body
            width: parent.width
            spacing: Theme.space.s3
        }
    }

    // A text field: the keyboard given to it goes to the text inside.
    component Field: FocusScope {
        id: field

        property alias text: input.text
        property string placeholder
        property bool secret
        signal accepted
        signal edited

        height: Theme.size.control.regular

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: Theme.dark ? "#181818" : "#ffffff"
            border.width: 1
            border.color: input.activeFocus
                ? "transparent"
                : ((Theme.increaseContrast || Theme.showBorders)
                    ? (Theme.dark ? "#8e8c8a" : "#707070")
                    : (Theme.dark ? "#313030" : "#eeeeee"))
            Rectangle {
                visible: input.activeFocus
                anchors.fill: parent
                anchors.margins: -3
                radius: parent.radius + 3
                color: "transparent"
                border.width: 3
                border.color: Theme.accentName === "blue"
                    ? (Theme.dark ? "#2c6f9d" : "#97b7fb")
                    : Qt.alpha(Theme.accent.bg, Theme.dark ? 0.55 : 0.42)
            }
        }
        Label {
            anchors { fill: input }
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            visible: input.text === ""
            text: field.placeholder
            color: Theme.color.label.tertiary
            elide: Text.ElideRight
        }
        TextInput {
            id: input
            anchors { fill: parent; leftMargin: Theme.space.s2; rightMargin: Theme.space.s2 }
            Accessible.role: Accessible.EditableText
            Accessible.name: field.placeholder || Tr.t("Input")
            Accessible.passwordEdit: field.secret
            focus: true
            horizontalAlignment: TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            echoMode: field.secret ? TextInput.Password : TextInput.Normal
            activeFocusOnTab: true
            font.family: Theme.uiFont
            font.pixelSize: Theme.text.body.size
            color: Theme.color.label.primary
            selectionColor: Theme.textHighlight
            selectedTextColor: Theme.color.label.primary
            selectByMouse: true
            clip: true
            KeyNavigation.tab: field.KeyNavigation.tab
            KeyNavigation.backtab: field.KeyNavigation.backtab
            onAccepted: field.accepted()
            onTextEdited: field.edited()
            Keys.onEscapePressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } installer.back(); }
            Keys.onUpPressed: installer.move(-1)
            Keys.onDownPressed: installer.move(1)
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            acceptedButtons: Qt.NoButton
        }
    }

    // A field with its name before it and, when there is one, a line under it.
    component Asked: Item {
        property string label
        property string hint
        default property alias field: slot.data

        anchors.horizontalCenter: parent.horizontalCenter
        width: installer.sizes.label + Theme.space.s3 + installer.sizes.field
        height: slot.height + (hintLine.visible ? hintLine.height + Theme.space.s1 : 0)

        Label {
            id: askLabel
            anchors.left: parent.left
            width: installer.sizes.label
            height: slot.height
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            text: label
        }
        Item {
            id: slot
            anchors { left: askLabel.right; leftMargin: Theme.space.s3 }
            width: installer.sizes.field
            height: Theme.size.control.regular
        }
        Label {
            id: hintLine
            anchors { left: slot.left; right: slot.right; top: slot.bottom; topMargin: Theme.space.s1 }
            horizontalAlignment: Text.AlignLeft
            visible: hint !== ""
            wrapMode: Text.WordWrap
            text: hint
            style: Theme.text.footnote
            color: Theme.color.label.secondary
        }
    }

    // A row of a list: a network, a time zone.
    component Choice: Item {
        id: choice

        property bool chosen
        property string text
        property string note
        property string glyph
        property string trailing
        signal picked

        height: installer.sizes.row

        Rectangle {
            anchors { fill: parent; leftMargin: Theme.space.s1; rightMargin: Theme.space.s1; topMargin: 2; bottomMargin: 2 }
            radius: 6
            color: choice.chosen ? Theme.accent.bg : "transparent"
        }
        Label {
            id: words
            anchors { left: parent.left; leftMargin: Theme.space.s3; verticalCenter: parent.verticalCenter }
            width: Math.min(implicitWidth, parent.width - 2 * Theme.space.s3 - ends.width - noteWords.implicitWidth)
            elide: Text.ElideRight
            text: choice.text
            color: choice.chosen ? Theme.accent.fg : Theme.color.label.primary
        }
        Label {
            id: noteWords
            anchors { left: words.right; leftMargin: Theme.space.s2; verticalCenter: parent.verticalCenter }
            visible: choice.note !== ""
            text: choice.note
            style: Theme.text.callout
            color: choice.chosen ? Theme.accent.fg : Theme.color.label.secondary
        }
        Row {
            id: ends
            anchors { right: parent.right; rightMargin: Theme.space.s3; verticalCenter: parent.verticalCenter }
            spacing: Theme.space.s2

            Icon {
                visible: choice.glyph !== ""
                name: choice.glyph
                size: Theme.size.menubar.icon
                color: choice.chosen ? Theme.accent.fg : Theme.color.label.secondary
            }
            Icon {
                visible: choice.trailing !== ""
                name: choice.trailing
                size: Theme.size.menubar.icon
                color: choice.chosen ? Theme.accent.fg : Theme.color.label.secondary
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: choice.picked()
        }
    }
}

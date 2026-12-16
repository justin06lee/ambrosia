import QtQuick
import QtQuick.Effects
import Ambrosia
import Files

// Go ▸ Go to Folder… (⇧⌘G), pixel-matched to macOS 26 Finder's floating
// path sheet: 460×183 pt, radius 16, #272625 Dark / #ffffff Light, top 36 pt
// path input with circular × clear button, "Go to:" header, and live accent
// breadcrumb pill showing the resolved segments with the target bolded.
Item {
    id: sheet

    required property var finder
    property string lastPath: ""

    readonly property string homeDir: {
        const s = Places.place("home").toString();
        return s.startsWith("file://") ? decodeURIComponent(s.slice(7)).replace(/\/+$/, "") : "/home";
    }

    function expand(raw) {
        const t = (raw ?? "").trim();
        if (t === "" || t === "~")
            return homeDir;
        if (t.startsWith("~/"))
            return homeDir + t.slice(1);
        if (t.startsWith("/"))
            return t;
        const cur = finder.url.toString();
        const base = cur.startsWith("file://") ? decodeURIComponent(cur.slice(7)).replace(/\/+$/, "") : homeDir;
        return base + "/" + t;
    }

    readonly property string resolvedPath: {
        const full = expand(input.text);
        return full.length > 1 ? full.replace(/\/+$/, "") : full;
    }

    readonly property var segments: {
        const p = resolvedPath;
        if (p === "/")
            return ["/"];
        return p.split("/").filter(s => s.length > 0);
    }

    function open(initialText) {
        if (initialText !== undefined) {
            input.text = initialText;
        } else if (lastPath !== "") {
            input.text = lastPath;
        } else {
            const cur = finder.url.toString();
            let p = cur.startsWith("file://") ? decodeURIComponent(cur.slice(7)) : homeDir;
            if (p === homeDir)
                p = "~";
            else if (p.startsWith(homeDir + "/"))
                p = "~" + p.slice(homeDir.length);
            input.text = p;
        }
        visible = true;
        input.forceActiveFocus();
        input.selectAll();
    }

    function dismiss() {
        visible = false;
        finder.panelFocus();
    }

    function submit() {
        const raw = input.text.trim();
        if (raw === "") {
            dismiss();
            return;
        }
        const targetPath = resolvedPath;
        const targetUrl = Qt.url("file://" + targetPath);
        lastPath = raw;
        visible = false;
        finder.go(targetUrl);
        finder.panelFocus();
    }

    visible: false

    // Clicking outside the floating card dismisses it, over macOS 26's soft window dim.
    Rectangle {
        anchors.fill: parent
        radius: Finder.windowRadius
        color: Theme.dark ? "#2e000000" : "#22000000"
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: sheet.dismiss()
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.min(102, Math.max(44, Math.round((parent.height - height) * 0.41)))
        width: 460
        height: 183
        radius: 16
        color: Theme.dark ? "#2c2b2a" : "#ffffff"
        border.width: 1
        border.color: Theme.dark ? "#464543" : "#14000000"
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: Theme.dark ? 0.52 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        // Absorb clicks on the card itself.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        // Top 35.5 pt path input header (34.5 pt fill + 1 pt divider at y=34.5).
        Rectangle {
            id: topBar
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: 35
            topLeftRadius: 15.5
            topRightRadius: 15.5
            color: Theme.dark ? "#272624" : "#ffffff"

            TextInput {
                id: input
                x: 16
                width: parent.width - 52
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.uiFont
                font.pixelSize: 15
                color: Theme.dark ? "#ffffff" : "#000000"
                selectionColor: Theme.dark ? "#3f638b" : "#b3d7ff"
                selectedTextColor: Theme.dark ? "#ffffff" : "#000000"
                clip: true
                selectByMouse: true
                renderType: Text.NativeRendering
                Keys.onReturnPressed: sheet.submit()
                Keys.onEnterPressed: sheet.submit()
                Keys.onEscapePressed: sheet.dismiss()
            }

            Label {
                visible: input.text.length === 0
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                text: "Go to Folder"
                font.pixelSize: 15
                color: Theme.color.label.tertiary
            }

            // Circular × clear button.
            Rectangle {
                visible: input.text.length > 0
                anchors.right: parent.right
                anchors.rightMargin: 16.5
                anchors.verticalCenter: parent.verticalCenter
                width: 14
                height: 14
                radius: 7
                color: Theme.dark ? "#9a9998" : "#808080"
                opacity: clearArea.pressed ? 0.7 : 1
                Glyph {
                    anchors.centerIn: parent
                    name: "close"
                    size: 8
                    color: Theme.dark ? "#272624" : "#ffffff"
                }
                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    anchors.margins: -4
                    onClicked: {
                        input.text = "";
                        input.forceActiveFocus();
                    }
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.dark ? "#464644" : "#e8e8e8"
            }
        }

        // "Go to:" section label.
        Label {
            x: 19
            y: 49
            text: "Go to:"
            font.pixelSize: 12
            font.weight: 600
            color: Theme.dark ? "#7d7c7b" : "#9c9c9c"
        }

        // Highlighted live breadcrumb pill.
        Rectangle {
            visible: input.text.trim().length > 0
            x: 10
            y: 68
            width: parent.width - 20
            height: 22
            radius: 7
            color: Theme.dark ? "#0059d1" : "#0064e1"
            clip: true

            Row {
                id: crumbRow
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Repeater {
                    model: sheet.segments
                    Row {
                        required property string modelData
                        required property int index
                        readonly property bool isLast: index === sheet.segments.length - 1
                        spacing: 4
                        Label {
                            visible: index > 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: "›"
                            font.pixelSize: 13
                            color: "#cce8ff"
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            font.pixelSize: 13
                            font.weight: isLast ? 700 : 400
                            color: "#ffffff"
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: sheet.submit()
            }
        }
    }
}

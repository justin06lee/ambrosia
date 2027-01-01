import QtQuick
import Ambrosia
import Photos

// macOS 27.3 Photos Edit mode right-hand adjustment/filter/crop inspector panel.
Rectangle {
    id: panel
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property string photoPath
    property bool dark: Theme.dark
    property string tab: "adjust" // "adjust" | "filters" | "crop"
    property var params: ({
        exposure: 0.0, contrast: 0.0, highlights: 0.0, shadows: 0.0,
        saturation: 1.0, warmth: 0.0, bw: false, filter: "Original", crop: "original"
    })
    property bool hasEdits: false
    property bool comparing: false

    signal closeRequested()
    signal compareHeld(bool held)

    function loadFor(path) {
        if (!path)
            return;
        params = Object.assign({}, Library.editParams(path));
        hasEdits = Library.hasEdits(path);
    }
    function commitPatch(patch) {
        if (!photoPath)
            return;
        const next = Object.assign({}, params, patch);
        params = next;
        if (Library.applyEdits(photoPath, next))
            hasEdits = true;
    }
    function runAutoEnhance() {
        if (!photoPath)
            return;
        const res = Library.autoEnhance(photoPath);
        if (res && res.exposure !== undefined) {
            params = res;
            hasEdits = true;
        }
    }
    function revert() {
        if (!photoPath)
            return;
        Library.revertEdits(photoPath);
        loadFor(photoPath);
    }

    onPhotoPathChanged: loadFor(photoPath)
    Component.onCompleted: loadFor(photoPath)

    width: 268
    color: panel.dark ? "#222120" : "#f5f5f5"

    Rectangle {
        anchors.left: parent.left
        width: 0.5
        height: parent.height
        color: panel.dark ? "#3b3a39" : "#dcdcdc"
    }

    component SliderRow: Item {
        id: sr
        property string label
        property real minVal: -1.0
        property real maxVal: 1.0
        property real value: 0.0
        property real defaultVal: 0.0
        signal moved(real v)
        width: parent ? parent.width : 236
        height: 36
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: sr.label
        Keys.onLeftPressed: event => {
            const step = (sr.maxVal - sr.minVal) * 0.05;
            sr.moved(Math.round(Math.max(sr.minVal, sr.value - step) * 100) / 100);
            event.accepted = true;
        }
        Keys.onRightPressed: event => {
            const step = (sr.maxVal - sr.minVal) * 0.05;
            sr.moved(Math.round(Math.min(sr.maxVal, sr.value + step) * 100) / 100);
            event.accepted = true;
        }

        Label {
            anchors.left: parent.left
            y: 0
            text: sr.label
            font.pixelSize: 11
            color: panel.dark ? "#d8d7d6" : "#3a3a3a"
        }
        Label {
            anchors.right: parent.right
            y: 0
            text: Math.round(sr.value * 100) + "%"
            font.pixelSize: 10
            color: panel.dark ? "#9a9998" : "#777777"
        }
        Item {
            y: 17
            width: parent.width
            height: 16
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 3
                radius: 1.5
                color: panel.dark ? "#444342" : "#d4d4d4"
            }
            Rectangle {
                readonly property real frac: Math.max(0, Math.min(1, (sr.value - sr.minVal) / Math.max(1e-6, sr.maxVal - sr.minVal)))
                x: frac * (parent.width - width)
                anchors.verticalCenter: parent.verticalCenter
                width: 12; height: 12; radius: 6
                color: "#ffffff"
                border.width: sr.activeFocus ? 1.5 : 0.5
                border.color: sr.activeFocus ? Theme.accent.bg : (panel.dark ? "#666666" : "#bdbdbd")
            }
            MouseArea {
                anchors.fill: parent
                function setAt(mx) {
                    const f = Math.max(0, Math.min(1, mx / Math.max(1, width)));
                    const v = Math.round((sr.minVal + f * (sr.maxVal - sr.minVal)) * 100) / 100;
                    sr.moved(v);
                }
                onPressed: (m) => setAt(m.x)
                onPositionChanged: (m) => { if (pressed) setAt(m.x); }
                onDoubleClicked: sr.moved(sr.defaultVal)
            }
        }
    }

    Column {
        anchors.left: parent.left; anchors.leftMargin: 16
        anchors.right: parent.right; anchors.rightMargin: 16
        y: 12
        height: parent.height - 24
        spacing: 12

        // Segmented Adjust / Filters / Crop bar
        Rectangle {
            width: parent.width
            height: 26
            radius: 7
            color: panel.dark ? "#333231" : "#e5e5e5"
            Row {
                anchors.fill: parent
                anchors.margins: 2
                Repeater {
                    model: [{ id: "adjust", label: qsTr("Adjust") }, { id: "filters", label: qsTr("Filters") }, { id: "crop", label: qsTr("Crop") }]
                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width / 3
                        height: parent.height
                        radius: 5
                        color: panel.tab === modelData.id ? (panel.dark ? "#545352" : "#ffffff") : "transparent"
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData.label
                        Accessible.checked: panel.tab === modelData.id
                        Label {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 11
                            font.weight: panel.tab === modelData.id ? 600 : 500
                            color: panel.dark ? "#fafafa" : "#111111"
                        }
                        MouseArea { anchors.fill: parent; onClicked: panel.tab = modelData.id }
                    }
                }
            }
        }

        // Adjust tab
        Column {
            visible: panel.tab === "adjust"
            width: parent.width
            spacing: 8

            PushButton {
                width: parent.width
                height: 26
                text: qsTr("Auto Enhance")
                onClicked: panel.runAutoEnhance()
            }
            SliderRow { label: qsTr("Exposure"); minVal: -1; maxVal: 1; value: panel.params.exposure ?? 0; onMoved: (v) => panel.commitPatch({ exposure: v }) }
            SliderRow { label: qsTr("Contrast"); minVal: -1; maxVal: 1; value: panel.params.contrast ?? 0; onMoved: (v) => panel.commitPatch({ contrast: v }) }
            SliderRow { label: qsTr("Highlights"); minVal: -1; maxVal: 1; value: panel.params.highlights ?? 0; onMoved: (v) => panel.commitPatch({ highlights: v }) }
            SliderRow { label: qsTr("Shadows"); minVal: -1; maxVal: 1; value: panel.params.shadows ?? 0; onMoved: (v) => panel.commitPatch({ shadows: v }) }
            SliderRow { label: qsTr("Saturation"); minVal: 0; maxVal: 2; defaultVal: 1; value: panel.params.saturation ?? 1; onMoved: (v) => panel.commitPatch({ saturation: v }) }
            SliderRow { label: qsTr("Warmth"); minVal: -1; maxVal: 1; value: panel.params.warmth ?? 0; onMoved: (v) => panel.commitPatch({ warmth: v }) }
            Row {
                width: parent.width
                spacing: 8
                Rectangle {
                    id: bwCheck
                    width: 15; height: 15; radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: panel.params.bw ? Theme.accent.bg : (panel.dark ? "#403f3e" : "#dcdcdc")
                    border.width: bwCheck.activeFocus ? 1.5 : 0
                    border.color: Theme.accent.bg
                    activeFocusOnTab: true
                    Accessible.role: Accessible.CheckBox
                    Accessible.name: qsTr("Black & White")
                    Accessible.checked: !!panel.params.bw
                    Keys.onSpacePressed: (e) => { panel.commitPatch({ bw: !panel.params.bw }); e.accepted = true; }
                    Keys.onReturnPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } panel.commitPatch({ bw: !panel.params.bw }); e.accepted = true; }
                    Label { visible: !!panel.params.bw; anchors.centerIn: parent; text: "✓"; font.pixelSize: 10; font.weight: 700; color: "#ffffff" }
                    MouseArea { anchors.fill: parent; onClicked: panel.commitPatch({ bw: !panel.params.bw }) }
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Black & White")
                    font.pixelSize: 12
                    color: panel.dark ? "#e5e5e5" : "#222222"
                    MouseArea { anchors.fill: parent; onClicked: panel.commitPatch({ bw: !panel.params.bw }) }
                }
            }
        }

        // Filters tab
        Column {
            visible: panel.tab === "filters"
            width: parent.width
            spacing: 6
            Repeater {
                model: [
                    { key: "Original", label: qsTr("Original") },
                    { key: "Vivid", label: qsTr("Vivid") },
                    { key: "Vivid Warm", label: qsTr("Vivid Warm") },
                    { key: "Dramatic", label: qsTr("Dramatic") },
                    { key: "Silvertone", label: qsTr("Silvertone") },
                    { key: "Noir", label: qsTr("Noir") },
                    { key: "Mono", label: qsTr("Mono") },
                ]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: (panel.params.filter || "Original") === modelData.key
                    width: parent.width
                    height: 30
                    radius: 7
                    color: active ? Theme.accent.bg : (panel.dark ? "#302f2e" : "#e9e9e9")
                    border.width: activeFocus ? 1.5 : 0
                    border.color: Theme.accent.bg
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.label
                    Accessible.checked: active
                    Keys.onSpacePressed: (e) => { panel.commitPatch({ filter: modelData.key }); e.accepted = true; }
                    Keys.onReturnPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } panel.commitPatch({ filter: modelData.key }); e.accepted = true; }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        font.pixelSize: 12
                        font.weight: active ? 600 : 400
                        color: active ? "#ffffff" : (panel.dark ? "#ececec" : "#1a1a1a")
                    }
                    MouseArea { anchors.fill: parent; onClicked: panel.commitPatch({ filter: modelData.key }) }
                }
            }
        }

        // Crop tab
        Column {
            visible: panel.tab === "crop"
            width: parent.width
            spacing: 6
            Label {
                text: qsTr("Aspect Ratio")
                font.pixelSize: 11
                font.weight: 600
                color: panel.dark ? "#b0aeac" : "#666666"
            }
            Repeater {
                model: [
                    { id: "original", label: qsTr("Original") },
                    { id: "1:1", label: qsTr("Square (1:1)") },
                    { id: "16:9", label: qsTr("Widescreen (16:9)") },
                    { id: "4:3", label: qsTr("Classic (4:3)") },
                    { id: "3:2", label: qsTr("35mm (3:2)") }
                ]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool active: (panel.params.crop || "original") === modelData.id
                    width: parent.width
                    height: 30
                    radius: 7
                    color: active ? Theme.accent.bg : (panel.dark ? "#302f2e" : "#e9e9e9")
                    border.width: activeFocus ? 1.5 : 0
                    border.color: Theme.accent.bg
                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.label
                    Accessible.checked: active
                    Keys.onSpacePressed: (e) => { panel.commitPatch({ crop: modelData.id }); e.accepted = true; }
                    Keys.onReturnPressed: (e) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { e.accepted = false; return; } panel.commitPatch({ crop: modelData.id }); e.accepted = true; }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        font.pixelSize: 12
                        font.weight: active ? 600 : 400
                        color: active ? "#ffffff" : (panel.dark ? "#ececec" : "#1a1a1a")
                    }
                    MouseArea { anchors.fill: parent; onClicked: panel.commitPatch({ crop: modelData.id }) }
                }
            }
        }
    }

    // Bottom footer: Hold-to-Compare Original + Revert + Done
    Column {
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        spacing: 6
        Rectangle {
            width: parent.width
            height: 24
            radius: 6
            visible: panel.hasEdits
            color: panel.comparing ? Theme.accent.bg : (panel.dark ? "#333336" : "#e5e5e7")
            Label {
                anchors.centerIn: parent
                text: panel.comparing ? qsTr("Showing Original") : qsTr("Hold to Compare Original (M)")
                font.pixelSize: 11
                font.weight: 500
                color: panel.comparing ? "#ffffff" : (panel.dark ? "#e8e8e8" : "#1c1c1e")
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: panel.compareHeld(true)
                onReleased: panel.compareHeld(false)
                onCanceled: panel.compareHeld(false)
            }
        }
        Row {
            width: parent.width
            spacing: 8
            PushButton {
                width: parent.width - 76
                height: 26
                text: qsTr("Revert to Original")
                enabled: panel.hasEdits
                onClicked: panel.revert()
            }
            PushButton {
                width: 68
                height: 26
                text: qsTr("Done")
                primary: true
                onClicked: panel.closeRequested()
            }
        }
    }
}

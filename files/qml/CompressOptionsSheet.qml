import QtQuick
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia

// Finder Compress With Options Sheet (Finder.app/CompressWithOptions.nib, 454x100).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 454
    implicitHeight: 100
    visible: false
    z: 45
    clip: true

    property var finder: null
    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false
    property bool activeControls: true
    property alias cardItem: card

    property string selectedFormat: "Zip archive"
    property var formatOptions: ["Zip archive", "Zstandard archive (.tar.zst)", "CPIO archive", "CPGZ archive"]
    function formatLabel(fmt) {
        if (fmt === "Zip archive") return qsTr("Zip archive");
        if (fmt === "Zstandard archive (.tar.zst)") return qsTr("Zstandard archive (.tar.zst)");
        if (fmt === "CPIO archive") return qsTr("CPIO archive");
        if (fmt === "CPGZ archive") return qsTr("CPGZ archive");
        return String(fmt ?? "");
    }
    property string optionText: matchNib ? "<<do not localize>>" : qsTr("Encrypt with password")
    property bool optionChecked: false
    property var targetUrls: []
    property var onCompress: null

    signal formatPopupClicked()
    signal cancelClicked()
    signal compressClicked()

    function open(urls, cb) {
        targetUrls = urls || [];
        selectedFormat = "Zip archive";
        optionChecked = false;
        onCompress = cb || null;
        visible = true;
    }

    function dismiss() {
        visible = false;
        onCompress = null;
        cancelClicked();
    }

    function submit() {
        const cb = onCompress;
        const urls = targetUrls;
        const fmt = selectedFormat;
        const encrypt = optionChecked;
        visible = false;
        onCompress = null;
        compressClicked();
        if (cb)
            cb(urls, fmt, encrypt);
    }

    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: root.visible && !root.matchNib
        onActivated: root.dismiss()
    }
    Shortcut {
        sequences: ["Return", "Enter"]
        enabled: root.visible && !root.matchNib
        onActivated: root.submit()
    }
    Platform.Menu {
        id: formatMenu
        onAboutToShow: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen++
        onAboutToHide: if (Window.window && Window.window.menusOpen !== undefined) Window.window.menusOpen = Math.max(0, Window.window.menusOpen - 1)
        Instantiator {
            model: root.formatOptions
            delegate: Platform.MenuItem {
                required property string modelData
                text: root.formatLabel(modelData).replace(/&/g, "&&")
                checkable: true
                checked: root.selectedFormat === modelData
                onTriggered: {
                    root.selectedFormat = modelData;
                    if (modelData !== "Zip archive")
                        root.optionChecked = false;
                    root.formatPopupClicked();
                }
            }
            onObjectAdded: (index, object) => formatMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => formatMenu.removeItem(object)
        }
    }

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e5e5e5" : "#262626"
    readonly property color textDisabled: dk ? "#6d6d6d" : "#c3c3c3"
    readonly property color ctrlFill: dk ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dk ? "#484747" : "#dadada"
    readonly property color cbOff: dk ? "#403f3f" : "#ebebeb"
    readonly property color cbDis: dk ? "#343232" : "#f5f5f5"
    readonly property color cbOn: activeControls ? Theme.accent.bg : (dk ? "#4c4b4b" : "#e2e2e2")
    readonly property color cbTick: activeControls ? "#ffffff" : textControl
    readonly property color chevronColor: dk ? "#e5e5e5" : "#262626"
    readonly property bool optionEnabled: !matchNib && selectedFormat === "Zip archive"

    Rectangle {
        visible: !root.matchNib
        anchors.fill: parent
        color: root.dk ? "#40000000" : "#26000000"
    }
    MouseArea {
        visible: !root.matchNib
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: (mouse) => mouse.accepted = true
        onWheel: (wheel) => wheel.accepted = true
    }

    Rectangle {
        id: card
        anchors.centerIn: root.matchNib ? undefined : parent
        anchors.left: root.matchNib ? parent.left : undefined
        y: 0
        width: 454
        height: 100
        radius: root.matchNib ? 0 : 16
        color: root.bgColor
        border.width: root.matchNib ? 0 : 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"
        layer.enabled: !root.matchNib
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: root.dk ? 0.45 : 0.22
            shadowBlur: 1
            shadowVerticalOffset: 10
            blurMax: 48
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: (mouse) => mouse.accepted = true
        }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 24.5
        width: 131
        height: 16
        text: qsTr("Compression format:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Format popup (155, 20, 279x24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 155
        y: 20
        width: 279
        height: 24
        radius: 7
        color: popMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: root.formatLabel(root.selectedFormat)
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            property color ink: root.chevronColor
            onInkChanged: requestPaint()
            anchors.right: parent.right
            anchors.rightMargin: 8
            y: 4.5
            width: 12
            height: 15
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.8, 6.0); ctx.lineTo(6.0, 2.8); ctx.lineTo(9.2, 6.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.8, 9.4); ctx.lineTo(6.0, 12.6); ctx.lineTo(9.2, 9.4)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: formatMenu.open(parent)
        }
    }

    // Option checkbox (20, 62, 16x16)
    Item {
        anchors.left: parent.left
        anchors.leftMargin: 20
        y: 62
        width: 220
        height: 16

        Rectangle {
            anchors.left: parent.left
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: !root.optionEnabled ? root.cbDis : (root.optionChecked ? root.cbOn : root.cbOff)

            Canvas {
                visible: root.optionEnabled && root.optionChecked
                property color ink: root.cbTick
                onInkChanged: requestPaint()
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 22
            y: 0.5
            height: 16
            text: root.optionText
            textFormat: Text.PlainText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.optionEnabled ? root.textControl : root.textDisabled
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.optionEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.optionChecked = !root.optionChecked
        }
    }

    // Cancel (270.5, 56, 66x24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 270.5
        y: 56
        width: 66
        height: 24
        radius: 7
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Cancel")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.dismiss()
        }
    }

    // Compress (348.5, 56, 85.5x24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 348.5
        y: 56
        width: 85.5
        height: 24
        radius: 7
        color: compMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: qsTr("Compress")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: compMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.submit()
        }
    }
    }

    FocusTrap {
        active: root.visible && !root.matchNib
        target: card
    }
}

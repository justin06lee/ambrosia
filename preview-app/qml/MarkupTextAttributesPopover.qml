import QtQuick
import Ambrosia

// macOS 27.3 AnnotationKit.framework AKTextAttributesViewController.nib (263x112):
// Markup text attributes popover with font family popup, color well pill, size field+stepper, style & alignment controls.
Item {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 263
    implicitHeight: 112

    property bool dark: Theme.dark
    property bool matchNib: false

    property var fontOptions: [
        { key: "sans", label: "Helvetica" },
        { key: "serif", label: "Georgia" },
        { key: "mono", label: "Menlo" }
    ]
    property string fontKey: "sans"
    property string fontName: {
        if (matchNib)
            return "Item 1";
        for (let i = 0; i < fontOptions.length; ++i) {
            if (fontOptions[i].key === fontKey)
                return fontOptions[i].label;
        }
        return "Helvetica";
    }
    property bool fontMenuOpen: false
    property color swatchColor: "#000000"
    property string fontSizeText: matchNib ? "" : "18"
    property int minSize: 6
    property int maxSize: 200
    property int styleIndex: 1
    property bool boldOn: false
    property bool italicOn: false
    property bool underlineOn: false
    property int alignmentIndex: 1

    signal fontSelected(string key)
    signal sizeCommitted(int pt)
    signal incrementSize()
    signal decrementSize()
    signal boldToggled(bool on)
    signal italicToggled(bool on)
    signal underlineToggled(bool on)
    signal alignmentSelected(string align)
    signal colorWellClicked()

    function commitSizeInput(raw) {
        const parsed = parseInt(String(raw || "").trim(), 10);
        if (!Number.isFinite(parsed) || parsed < minSize || parsed > maxSize) {
            sizeInput.text = fontSizeText;
            return false;
        }
        if (matchNib)
            fontSizeText = String(parsed);
        sizeInput.text = String(parsed);
        sizeCommitted(parsed);
        return true;
    }

    onFontSizeTextChanged: if (sizeInput.text !== fontSizeText) sizeInput.text = fontSizeText

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color popupBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color segActiveBg: dark ? "#4f4d4d" : "#cdcdcd"
    readonly property color segDivider: dark ? "#646363" : "#b4b4b4"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepTopBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepMidLine: dark ? "#484646" : "#d5d5d5"
    readonly property color stepChevron: dark ? "#b8b7b7" : "#4a4a4a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Font family NSPopUpButton (x=12, y=11, w=86, h=24)
    Rectangle {
        id: fontPopupBtn
        objectName: "markupFontPopup"
        anchors.left: parent.left
        anchors.leftMargin: 12
        y: 11
        width: 86
        height: 24
        radius: 6
        color: root.popupBg

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignLeft
            text: root.fontName
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 5
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2)
                ctx.lineTo(7.0, 2.2)
                ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8)
                ctx.lineTo(7.0, 11.8)
                ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !root.matchNib
            cursorShape: Qt.PointingHandCursor
            onClicked: root.fontMenuOpen = !root.fontMenuOpen
        }
    }

    // Pill NSColorWell (x=218, y=11.5, w=34, h=24, r=12)
    Rectangle {
        objectName: "markupColorWell"
        anchors.left: parent.left
        anchors.leftMargin: 218
        y: 11.5
        width: 34
        height: 24
        radius: 12
        color: root.swatchColor
        border.width: root.dark ? 0.5 : 0
        border.color: root.dark ? "#353333" : "transparent"

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.fontMenuOpen = false;
                root.colorWellClicked();
            }
        }
    }

    // Font size NSTextField (x=12, y=44.5, w=67, h=24)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 12
        y: 44.5
        width: 67
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: sizeInput.activeFocus ? 2 : 1
        border.color: sizeInput.activeFocus ? Theme.accent.bg : root.fieldBorder

        TextInput {
            id: sizeInput
            objectName: "markupSizeInput"
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.fontSizeText
            onAccepted: root.commitSizeInput(text)
            onEditingFinished: if (!root.matchNib && text !== root.fontSizeText) root.commitSizeInput(text)
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // NSStepper (x=84, y=43.5, w=20, h=24, r=6)
    Canvas {
        anchors.left: parent.left
        anchors.leftMargin: 84
        y: 43.5
        width: 20
        height: 24
        property color topBg: root.stepTopBg
        property color botBg: root.stepBotBg
        property color midLine: root.stepMidLine
        property color chev: root.stepChevron
        onTopBgChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            // Clip to rounded pill
            ctx.beginPath()
            ctx.roundedRect(0, 0, 20, 24, 6, 6)
            ctx.clip()

            ctx.fillStyle = topBg
            ctx.fillRect(0, 0, 20, 12)
            ctx.fillStyle = botBg
            ctx.fillRect(0, 12, 20, 12)

            // Center hairline divider
            ctx.fillStyle = midLine
            ctx.fillRect(3, 11.5, 14, 1)

            // Up & down chevrons
            ctx.strokeStyle = chev
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(6.2, 8.2)
            ctx.lineTo(10.0, 4.4)
            ctx.lineTo(13.8, 8.2)
            ctx.moveTo(6.2, 15.8)
            ctx.lineTo(10.0, 19.6)
            ctx.lineTo(13.8, 15.8)
            ctx.stroke()

            ctx.restore()
        }

        MouseArea {
            objectName: "markupSizeIncBtn"
            anchors.left: parent.left; anchors.right: parent.right; y: 0; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.fontMenuOpen = false; root.incrementSize(); }
        }
        MouseArea {
            objectName: "markupSizeDecBtn"
            anchors.left: parent.left; anchors.right: parent.right; y: 12; height: 12
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.fontMenuOpen = false; root.decrementSize(); }
        }
    }

    // Text style NSSegmentedControl (B / I / U — x=147.5, y=44, w=72, h=24, r=6)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 147.5
        y: 44
        width: 72
        height: 24
        radius: 6
        color: root.btnBg

        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            Rectangle {
                visible: root.matchNib
                x: root.styleIndex * 24
                y: 0
                width: 24
                height: 24
                radius: 6
                color: root.segActiveBg
            }

            Repeater {
                model: [
                    { label: "B", key: "bold", objName: "markupStyleBold" },
                    { label: "I", key: "italic", objName: "markupStyleItalic" },
                    { label: "U", key: "underline", objName: "markupStyleUnderline" }
                ]
                Item {
                    required property var modelData
                    required property int index
                    objectName: modelData.objName
                    readonly property bool isOn: root.matchNib
                        ? (root.styleIndex === index)
                        : (index === 0 ? root.boldOn : (index === 1 ? root.italicOn : root.underlineOn))
                    x: index * 24
                    y: 0
                    width: 24
                    height: 24
                    Rectangle {
                        visible: !root.matchNib && parent.isOn
                        anchors.fill: parent
                        radius: 6
                        color: root.segActiveBg
                    }
                    Text {
                        visible: !root.matchNib
                        anchors.centerIn: parent
                        text: parent.modelData.label
                        color: root.btnText
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        font.bold: index === 0
                        font.italic: index === 1
                        font.underline: index === 2
                        renderType: Text.NativeRendering
                        font.variableAxes: ({ "opsz": 12 })
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.fontMenuOpen = false;
                            if (root.matchNib) {
                                root.styleIndex = index;
                            } else if (index === 0) {
                                root.boldToggled(!root.boldOn);
                            } else if (index === 1) {
                                root.italicToggled(!root.italicOn);
                            } else {
                                root.underlineToggled(!root.underlineOn);
                            }
                        }
                    }
                }
            }
        }
    }

    // Text alignment NSSegmentedControl (Left / Center / Right / Justified — x=11, y=77, w=241, h=24, r=6)
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 11
        y: 77
        width: 241
        height: 24
        radius: 6
        color: root.btnBg

        Item {
            anchors.fill: parent
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            Rectangle {
                x: root.alignmentIndex === 0 ? 0 : (root.alignmentIndex === 1 ? 60.5 : (root.alignmentIndex === 2 ? 120.5 : 181))
                y: 0
                width: root.alignmentIndex === 0 ? 60.5 : (root.alignmentIndex === 3 ? 60 : 60)
                height: 24
                radius: 6
                color: root.segActiveBg
            }

            // Divider between unselected adjacent segments (2 & 3)
            Rectangle {
                visible: root.alignmentIndex !== 2 && root.alignmentIndex !== 3
                anchors.left: parent.left
                anchors.leftMargin: 181
                y: 5
                width: 1
                height: 14
                color: root.segDivider
            }

            Canvas {
                anchors.fill: parent
                property color ink: root.btnText
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.fillStyle = ink

                    var centers = [30.25, 90.5, 150.75, 211.0]
                    var ys = [7.5, 10.5, 13.5, 16.5]
                    var lh = 1.25
                    var full = 13.0
                    var shortW = 8.5

                    for (var s = 0; s < 4; s++) {
                        var cx = centers[s]
                        var left = cx - full / 2
                        for (var i = 0; i < 4; i++) {
                            var w = (s === 3 || i % 2 === 0) ? full : shortW
                            var lx = left
                            if (s === 1) lx = cx - w / 2
                            else if (s === 2) lx = (cx + full / 2) - w
                            ctx.fillRect(lx, ys[i], w, lh)
                        }
                    }
                }
            }

            Repeater {
                model: ["left", "center", "right", "justify"]
                MouseArea {
                    required property string modelData
                    required property int index
                    objectName: "markupAlign_" + modelData
                    x: index * 60.25
                    y: 0
                    width: 60.25
                    height: 24
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.fontMenuOpen = false;
                        if (root.matchNib)
                            root.alignmentIndex = index;
                        root.alignmentSelected(modelData);
                    }
                }
            }
        }
    }

    // Font family inline menu overlay
    Rectangle {
        objectName: "markupFontMenu"
        visible: root.fontMenuOpen && !root.matchNib
        anchors.left: parent.left
        anchors.leftMargin: 12
        y: 37
        width: 124
        height: fontMenuCol.implicitHeight + 8
        radius: 8
        z: 10
        color: root.dark ? "#323030" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#4b4949" : "#d8d8d8"

        Column {
            id: fontMenuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 4
            spacing: 1
            Repeater {
                model: root.fontOptions
                Rectangle {
                    required property var modelData
                    objectName: "markupFontOpt_" + modelData.key
                    width: parent.width
                    height: 22
                    radius: 5
                    color: optMa.containsMouse ? Theme.accent.bg : "transparent"
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.fontKey === parent.modelData.key ? "✓" : ""
                        color: optMa.containsMouse ? "#ffffff" : root.btnText
                        font.family: Theme.uiFont
                        font.pixelSize: 11
                        renderType: Text.NativeRendering
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 22
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignLeft
                        text: parent.modelData.label
                        color: optMa.containsMouse ? "#ffffff" : root.btnText
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        renderType: Text.NativeRendering
                    }
                    MouseArea {
                        id: optMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.fontMenuOpen = false;
                            if (root.matchNib)
                                root.fontKey = parent.modelData.key;
                            root.fontSelected(parent.modelData.key);
                        }
                    }
                }
            }
        }
    }
}

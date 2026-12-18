import QtQuick
import Ambrosia

// Quartz Composer Core Image Kernel editor (QCImageKernelUI-view-501x435, 501x435pt).
// Measured against macOS 26 QuartzComposer QCImageKernelUI in Dark and Light modes.
Item {
    id: root
    implicitWidth: 501
    implicitHeight: 435
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool unionOfInputSamplerDods: false
    property bool showAdvancedSamplerOptions: false
    property bool editFilterFunction: false
    property string kernelSource: ""
    property string filterSource: ""
    property string leftStatus: ""
    property string rightStatus: ""

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color editorFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color bottomSepTop: dark ? "#393939" : "#e5e5e5"
    readonly property color bottomSepBot: dark ? "#393939" : "#dddddd"
    readonly property color checkText: dark ? "#dddddd" : "#262626"
    readonly property color checkUnchecked: dark ? "#343434" : "#dedede"
    readonly property color checkChecked: dark ? "#434343" : "#cdcdcd"
    readonly property color checkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color statusText: dark ? "#9e9e9e" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component KernelCheckRow: Item {
        property bool checked: false
        property string label: ""
        signal toggled()
        x: 10
        width: 480
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4
            color: parent.checked ? root.checkChecked : root.checkUnchecked

            Canvas {
                id: kChk
                anchors.fill: parent
                visible: parent.parent.checked
                property color glyphColor: root.checkGlyph
                onGlyphColorChanged: requestPaint()
                onVisibleChanged: if (visible) requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = glyphColor;
                    ctx.lineWidth = 1.7;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(3.4, 7.2);
                    ctx.lineTo(5.9, 9.8);
                    ctx.lineTo(10.8, 4.2);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 18
            y: 0
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.checkText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    KernelCheckRow {
        y: 4
        checked: root.unionOfInputSamplerDods
        label: "Define Output Image Domain of Definition as Union of Input Sampler DODs"
        onToggled: root.unionOfInputSamplerDods = !root.unionOfInputSamplerDods
    }

    KernelCheckRow {
        y: 24
        checked: root.showAdvancedSamplerOptions
        label: "Show Advanced Input Sampler Options"
        onToggled: root.showAdvancedSamplerOptions = !root.showAdvancedSamplerOptions
    }

    KernelCheckRow {
        y: 44
        checked: root.editFilterFunction
        label: "Edit Filter Function"
        onToggled: root.editFilterFunction = !root.editFilterFunction
    }

    // Top horizontal rule
    Rectangle {
        x: 0
        y: 66.5
        width: 501
        height: 1
        color: root.sepColor
    }

    // Left kernel source editor
    Rectangle {
        x: 0
        y: 68
        width: 251
        height: 346.5
        color: root.editorFill

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.kernelSource
            onTextChanged: root.kernelSource = text
            font.family: Theme.monoFont
            font.pixelSize: 11
            color: root.primaryText
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    // Right filter source editor
    Rectangle {
        x: 252
        y: 68
        width: 249
        height: 346.5
        color: root.editorFill

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.filterSource
            onTextChanged: root.filterSource = text
            font.family: Theme.monoFont
            font.pixelSize: 11
            color: root.primaryText
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    // Bottom status bar rules (with 1pt split gap at x=251)
    Rectangle {
        x: 0
        y: 414.5
        width: 251
        height: 0.5
        color: root.bottomSepTop
    }
    Rectangle {
        x: 0
        y: 415
        width: 251
        height: 0.5
        color: root.bottomSepBot
    }
    Rectangle {
        x: 252
        y: 414.5
        width: 249
        height: 0.5
        color: root.bottomSepTop
    }
    Rectangle {
        x: 252
        y: 415
        width: 249
        height: 0.5
        color: root.bottomSepBot
    }

    Text {
        x: 22
        y: 418.5
        width: 226
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.leftStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.statusText
        elide: Text.ElideRight
    }

    Text {
        x: 274
        y: 418.5
        width: 224
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.rightStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.statusText
        elide: Text.ElideRight
    }
}

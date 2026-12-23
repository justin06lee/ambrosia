import QtQuick
import Ambrosia

// Quartz Composer Core Image Kernel editor (QCImageKernelUI.nib, 501x435pt).
// Measured against macOS 27.3 QuartzComposer QCImageKernelUI in Dark and Light modes.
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color editorFill: "#f2f2f2"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color bottomSepColor: dark ? "#f4f4f4" : "#d9d9d9"
    readonly property color checkText: dark ? "#e3e2e2" : "#212121"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color primaryText: "#2c2c2c"
    readonly property color statusText: "#767676"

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
                    if (!ctx) return;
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

    // Left kernel source editor + status bar container
    Rectangle {
        x: 0
        y: 68
        width: 251
        height: 367
        color: root.editorFill

        TextEdit {
            x: 6
            y: 6
            width: parent.width - 12
            height: 334.5
            text: root.kernelSource
            onTextChanged: root.kernelSource = text
            font.family: Theme.monoFont
            font.pixelSize: 11
            color: root.primaryText
            wrapMode: TextEdit.Wrap
            clip: true
        }
    }

    // Right filter source editor + status bar container
    Rectangle {
        x: 252
        y: 68
        width: 249
        height: 367
        color: root.editorFill

        TextEdit {
            x: 6
            y: 6
            width: parent.width - 12
            height: 334.5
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
        height: 1
        color: root.bottomSepColor
    }
    Rectangle {
        x: 252
        y: 414.5
        width: 249
        height: 1
        color: root.bottomSepColor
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

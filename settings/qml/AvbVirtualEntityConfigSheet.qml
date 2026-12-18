// AvbVirtualEntityConfigSheet.qml — macOS 26 AVB Audio Virtual Entity Configuration sheet
// Nib: AVB Audio Configuration.app/AACInterfaceVirtualEntityConfigWindowController-win-522x618 (522x618)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 522
    implicitHeight: 618
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool configurableModel: false
    property bool fmtAm824: false
    property bool fmtIntAvtp: false
    property bool fmtFloatAvtp: false
    property bool sr441: false
    property bool sr48: false
    property bool sr882: false
    property bool sr96: false
    property bool sr1764: false
    property bool sr192: false
    property bool configPerStream: false
    property bool crfMediaClock: false
    property string channelsPerStream: ""
    property string inputStreams: ""
    property string outputStreams: ""
    property bool canEnable: false
    signal cancelClicked()
    signal enableClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color disBtnFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disBtnInk: Theme.dark ? "#666666" : "#a6a6a6"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color divColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    component RightCheckboxRow: Item {
        id: rcb
        property string label: ""
        property real labelX: 48
        property bool checked: false
        signal toggled()
        x: 0; width: 340; height: 16

        Text {
            x: rcb.labelX; y: 0; height: 16
            text: rcb.label
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 316; y: 0; width: 16; height: 16; radius: 4.5
            color: rcb.checked ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: rcbChk
                anchors.fill: parent
                visible: rcb.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                    ctx.stroke()
                }
                Connections { target: Theme; function onDarkChanged() { rcbChk.requestPaint() } }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: rcb.toggled() }
    }

    // Header description
    Text {
        x: 20; y: 20; width: 482; height: 34
        text: "The virtual audio entity can be activated using either the built-in model or a configurable model."
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 1.08
    }

    // Configurable entity model checkbox
    Rectangle {
        x: 20; y: 60; width: 16; height: 16; radius: 4.5
        color: root.configurableModel ? root.cbOnFill : root.cbOffFill
        Canvas {
            id: cfgModChk
            anchors.fill: parent
            visible: root.configurableModel
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: Theme; function onDarkChanged() { cfgModChk.requestPaint() } }
        }
    }
    Text {
        x: 42; y: 60; height: 16
        text: "Configurable entity model"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 20; y: 58; width: 220; height: 20
        onClicked: { root.configurableModel = !root.configurableModel; cfgModChk.requestPaint() }
    }

    // Stream formats
    RightCheckboxRow { y: 84;  label: "IEC 61883-6 AM824 Stream Format"; checked: root.fmtAm824; onToggled: root.fmtAm824 = !root.fmtAm824 }
    RightCheckboxRow { y: 108; label: "Integer AVTP Audio Format"; checked: root.fmtIntAvtp; onToggled: root.fmtIntAvtp = !root.fmtIntAvtp }
    RightCheckboxRow { y: 132; label: "Floating Point AVTP Audio Format"; checked: root.fmtFloatAvtp; onToggled: root.fmtFloatAvtp = !root.fmtFloatAvtp }

    Rectangle { x: 48; y: 158.5; width: 284; height: 1; color: root.divColor }

    // Supported Sample Rates
    Text {
        x: 48; y: 171; height: 16
        text: "Supported Sample Rates:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    RightCheckboxRow { y: 195; labelX: 76; label: "44.1 kHz"; checked: root.sr441; onToggled: root.sr441 = !root.sr441 }
    RightCheckboxRow { y: 219; labelX: 76; label: "48 kHz"; checked: root.sr48; onToggled: root.sr48 = !root.sr48 }
    RightCheckboxRow { y: 243; labelX: 76; label: "88.2 kHz"; checked: root.sr882; onToggled: root.sr882 = !root.sr882 }
    RightCheckboxRow { y: 267; labelX: 76; label: "96 kHz"; checked: root.sr96; onToggled: root.sr96 = !root.sr96 }
    RightCheckboxRow { y: 291; labelX: 76; label: "176.4 kHz"; checked: root.sr1764; onToggled: root.sr1764 = !root.sr1764 }
    RightCheckboxRow { y: 315; labelX: 76; label: "192 kHz"; checked: root.sr192; onToggled: root.sr192 = !root.sr192 }

    Rectangle { x: 48; y: 341.5; width: 284; height: 1; color: root.divColor }

    // Stream count & clock reference
    RightCheckboxRow { y: 354; label: "Configuration per stream count"; checked: root.configPerStream; onToggled: root.configPerStream = !root.configPerStream }
    RightCheckboxRow { y: 378; label: "Clock Reference Format Media Clock"; checked: root.crfMediaClock; onToggled: root.crfMediaClock = !root.crfMediaClock }

    Rectangle { x: 48; y: 404.5; width: 284; height: 1; color: root.divColor }

    // Numeric stream inputs
    Text {
        x: 48; y: 421; height: 16
        text: "Channels per stream:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 273; y: 416; width: 60; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.channelsPerStream; onTextChanged: root.channelsPerStream = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 48; y: 453; height: 16
        text: "Number of input streams:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 273; y: 448; width: 60; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.inputStreams; onTextChanged: root.inputStreams = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    Text {
        x: 48; y: 485; height: 16
        text: "Number of output streams:"
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 273; y: 480; width: 60; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            text: root.outputStreams; onTextChanged: root.outputStreams = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter; clip: true
        }
    }

    // Centered link speed warning well (#ffffff in Light, #1e1e1e in Dark)
    Rectangle {
        x: 48; y: 513; width: 454; height: 53
        color: Theme.dark ? "#1e1e1e" : "#ffffff"

        Text {
            x: 0; y: 0; width: 454; height: 53
            text: "Warning: This configuration has more streams than can be used at the current link speed of the interface. Some streams will not be usable without increasing to a higher link speed."
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.ctrlInk
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            lineHeight: 1.07
        }
    }

    // Cancel & disabled Enable virtual entity buttons
    Rectangle {
        x: 274; y: 574; width: 58; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 340; y: 574; width: 162; height: 24; radius: 6
        color: root.canEnable ? root.btnFill : root.disBtnFill
        Text {
            anchors.centerIn: parent; text: "Enable virtual entity"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.canEnable ? root.ctrlInk : root.disBtnInk
        }
        MouseArea { anchors.fill: parent; enabled: root.canEnable; onClicked: root.enableClicked() }
    }
}

import QtQuick
import Ambrosia

// Keychain Access Key Editor Sheet (KeyEditor.nib, 524x328).
// Pixel-matched against macOS 27.3 Golden Gate Keychain Access.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 524
    implicitHeight: 328
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool matchNib: false

    property int selectedTab: 0
    property bool showSelectedTabLabel: true
    property string keyName: ""
    property string kindText: ""
    property string usageText: "--"
    property string effectiveDateText: "--"
    property string expirationDateText: "--"
    property string commentsText: ""
    property string statusText: "status field"
    property bool saveEnabled: false

    signal saveChangesClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color boxBorder: dk ? "#454343" : "#ececec"
    readonly property color boxBorderInner: dk ? "#363434" : "#f4f4f4"
    readonly property color boxFill: dk ? "#2b2929" : "#f7f7f7"
    readonly property color segTrack: dk ? "#353333" : "#ebebeb"
    readonly property color segActive: dk ? "#242222" : "#ffffff"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#3f3d3d" : "#d2d2d2"
    readonly property color wellFill: dk ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dk ? "#353535" : "#e5e5e5"
    readonly property color btnEnabled: dk ? "#3b3939" : "#e4e4e4"
    readonly property color btnDisabled: dk ? "#333232" : "#ededed"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#717070" : "#b2b2b2"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Tab box (x=20..504, y=22..308, 2-px nested rim)
    Rectangle {
        x: 20
        y: 22
        width: 484
        height: 286
        radius: 6
        color: root.boxBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 5.5
            color: root.boxBorderInner

            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 5
                color: root.boxFill
            }
        }
    }

    // Top 2-tab bar: Attributes | Access Control (x=158, y=10.5, w=208.5, h=24)
    Rectangle {
        x: 158
        y: 10.5
        width: 208.5
        height: 24
        radius: 6
        color: root.segTrack

        Rectangle {
            x: root.selectedTab === 0 ? 2 : 87.5
            y: 2
            width: root.selectedTab === 0 ? 84.5 : 119
            height: 20
            radius: 5
            color: root.segActive
        }

        Repeater {
            model: [
                { label: "Attributes",     x: 0,    w: 87.5 },
                { label: "Access Control", x: 87.5, w: 121.0 }
            ]

            Item {
                x: modelData.x
                y: 0
                width: modelData.w
                height: 24

                Text {
                    visible: index !== root.selectedTab || (root.showSelectedTabLabel && !root.matchNib)
                    anchors.centerIn: parent
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    font.variableAxes: ({ opsz: 13 })
                    color: root.textControl
                    renderType: Text.NativeRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedTab = index
                }
            }
        }
    }

    // Key icon host (43, 59, 64x64)
    Item {
        id: keyIconHost
        x: 43
        y: 59
        width: 64
        height: 64
    }

    // Name row
    Text {
        x: 135.5
        y: 62
        width: 36
        height: 14
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 176.5
        y: 58
        width: 309.5
        height: 22
        radius: 5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.keyName
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            renderType: Text.NativeRendering
            clip: true
            onTextEdited: {
                root.keyName = text
                root.saveEnabled = true
            }
        }
    }

    // Metadata readout rows
    Repeater {
        model: [
            { label: "Kind:",            lx: 142.5, lw: 29.0, y: 89,  key: "kindText" },
            { label: "Usage:",           lx: 132.5, lw: 39.0, y: 111, key: "usageText" },
            { label: "Effective Date:",  lx: 92.0,  lw: 79.5, y: 133, key: "effectiveDateText" },
            { label: "Expiration Date:", lx: 86.0,  lw: 85.5, y: 155, key: "expirationDateText" }
        ]

        Item {
            Text {
                x: modelData.lx
                y: modelData.y
                width: modelData.lw
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Text {
                x: 177.5
                y: modelData.y
                width: 307.5
                height: 14
                text: root[modelData.key]
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }
        }
    }

    // Comments label & well (x=178.5, y=186, w=306.5, h=57)
    Text {
        x: 109.5
        y: 187
        width: 62
        height: 14
        text: "Comments:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 178.5
        y: 186
        width: 306.5
        height: 57
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        TextEdit {
            anchors.fill: parent
            anchors.margins: 4
            text: root.commentsText
            wrapMode: TextEdit.Wrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textPrimary
            renderType: Text.NativeRendering
            onTextChanged: if (text !== root.commentsText) { root.commentsText = text; root.saveEnabled = true }
        }
    }

    // Footer status + Save Changes
    Text {
        x: 40
        y: 268
        width: 344
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 390.5
        y: 265
        width: 94.5
        height: 20
        radius: 5
        color: root.saveEnabled ? root.btnEnabled : root.btnDisabled

        Text {
            anchors.centerIn: parent
            text: "Save Changes"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.saveEnabled ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.saveEnabled
            onClicked: root.saveChangesClicked()
        }
    }
}

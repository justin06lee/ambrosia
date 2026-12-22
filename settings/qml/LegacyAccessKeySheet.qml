import QtQuick
import Ambrosia

// macOS 27.3 AOSUI.framework AOSUIAccountContactsAccessKeyViewController.nib (485x396):
// Legacy contact access key sheet with QR slot, key string, Copy/Print actions, dividers, and Done.
Item {
    id: root
    implicitWidth: 485
    implicitHeight: 396

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "Caroline's Access Key" : "Legacy Contact Access Key"
    property string subtitleText: matchNib
        ? "Caroline can use this key to access your Apple account after you've passed away."
        : "Your legacy contact can use this access key to request access to your account."
    property string accessKeyText: matchNib ? "Multiline Label" : "ABCD-1234-EFGH-5678-IJKL-9012"

    signal copyAccessKeyClicked()
    signal printCopyClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 445
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 20
        y: 40
        width: 445
        text: root.subtitleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    // Top horizontal rule (x=20, y=68.5, w=445, h=1)
    Rectangle {
        x: 20
        y: 68.5
        width: 445
        height: 1
        color: root.ruleColor
    }

    // QR code container slot (x=182.5, y=98, 120x120)
    Item {
        id: qrSlot
        x: 182.5
        y: 98
        width: 120
        height: 120
    }

    Text {
        x: 20
        y: 238
        width: 445
        horizontalAlignment: Text.AlignHCenter
        text: root.accessKeyText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
    }

    // Copy Access Key button
    Rectangle {
        x: 226
        y: 293
        width: 128.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Copy Access Key"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.copyAccessKeyClicked()
        }
    }

    // Print a Copy button
    Rectangle {
        x: 366.5
        y: 293
        width: 98.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Print a Copy"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.printCopyClicked()
        }
    }

    // Bottom horizontal rule (x=20, y=336.5, w=445, h=1)
    Rectangle {
        x: 20
        y: 336.5
        width: 445
        height: 1
        color: root.ruleColor
    }

    // Done button
    Rectangle {
        x: 409
        y: 356
        width: 56
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}

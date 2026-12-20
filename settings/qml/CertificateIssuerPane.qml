import QtQuick
import Ambrosia

// Certificate Assistant Choose Issuer pane (ChooseIssuer, 620x325).
// Pixel-matched against macOS 27.3 Certificate Assistant.app (ChooseIssuer.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 620
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var issuers: []
    property int selectedIndex: -1
    property string detailsText: ""

    signal learnMoreClicked()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerDivider: dark ? "#414141" : "#e5e5e5"
    readonly property color headerBottom: dark ? "#393939" : "#e5e5e5"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 14
        y: 11
        width: 592
        text: "Please choose an issuer for the certificate. An issuer signs the certificate you are going to create."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Upper issuer table (16, 45, 588x99)
    Rectangle {
        x: 16
        y: 45
        width: 588
        height: 99
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        // Table header (27pt tall + 1pt bottom line)
        Item {
            x: 1
            y: 1
            width: 586
            height: 27

            Text {
                x: 0
                y: 0
                width: 227
                height: 27
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Identity"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelText
            }
            Rectangle {
                x: 227
                y: 6
                width: 1
                height: 16
                color: root.headerDivider
            }
            Text {
                x: 228
                y: 0
                width: 358
                height: 27
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "Keychain"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.labelText
            }
        }
        Rectangle {
            x: 1
            y: 28
            width: 586
            height: 1
            color: root.headerBottom
        }
        Rectangle {
            visible: root.dark
            x: 1
            y: 29
            width: 586
            height: 0.5
            color: "#343434"
        }

        ListView {
            x: 1
            y: 29
            width: 586
            height: 69
            clip: true
            model: root.issuers
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index ? Theme.accent : "transparent"
                Text {
                    x: 8
                    width: 215
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.identity !== undefined ? String(modelData.identity) : String(modelData)
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    elide: Text.ElideRight
                }
                Text {
                    x: 235
                    width: 344
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.keychain !== undefined ? String(modelData.keychain) : ""
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    elide: Text.ElideRight
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }

    // Lower borderless certificate detail view (16, 151, 588x115)
    Rectangle {
        x: 16
        y: 151
        width: 588
        height: 115
        color: root.tableFill

        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            contentHeight: detailLbl.implicitHeight
            Text {
                id: detailLbl
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.detailsText
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: root.labelText
            }
        }
    }

    Rectangle {
        x: 16
        y: 281
        width: 103
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Learn More…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.learnMoreClicked() }
    }
}

import QtQuick
import Ambrosia

// Printer Sharing Settings pane (PrinterService-view-424x287, 424x287pt).
// Measured against macOS 27.3 PrinterService in Dark and Light modes.
Item {
    id: root
    implicitWidth: 424
    implicitHeight: 287
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool embedded: false
    property string statusHeading: "Printer Sharing is On"
    property string errorText: ""
    // Each printer entry may be a string or { name, title, shared }.
    property var printers: []
    property var users: []

    signal openPrintersSettingsRequested()
    signal printerShareToggled(string name, bool nextShared)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.embedded ? "transparent" : root.bgColor
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 28
        y: 0
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusHeading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 24
        wrapMode: Text.WordWrap
        text: qsTr("Printer Sharing allows other people to use printers connected to\nthis computer.")
        font.family: Theme.uiFont
        font.pixelSize: 11
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 174.5
        y: 65
        width: 244.5
        height: 24
        radius: 6
        color: openMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: qsTr("Open Printers & Scanners Settings...")
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: openMa
            objectName: "sharingOpenPrintersBtn"
            anchors.fill: parent
            onClicked: root.openPrintersSettingsRequested()
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 6
        y: 95
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: qsTr("Printers:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 5
        y: 117
        width: 162
        height: 139
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.printers
            delegate: Item {
                id: pRow
                required property var modelData
                readonly property bool isObj: modelData !== null && typeof modelData === "object"
                readonly property string pName: isObj ? String(modelData.name || "") : String(modelData || "")
                readonly property string pTitle: isObj ? String(modelData.title || modelData.name || "") : String(modelData || "")
                readonly property bool pShared: isObj ? Boolean(modelData.shared) : false
                objectName: "sharingPrinterRow_" + pName
                width: ListView.view ? ListView.view.width : 160
                height: 22
                Rectangle {
                    visible: pRow.isObj
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12; height: 12; radius: 3
                    color: pRow.pShared ? Theme.accent.bg : (root.dark ? "#3a3939" : "#e6e6e6")
                    Text {
                        anchors.centerIn: parent
                        text: pRow.pShared ? "✓" : ""
                        font.family: Theme.uiFont; font.pixelSize: 9; color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: pRow.isObj ? 24 : 8
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: pRow.pTitle
                    elide: Text.ElideRight
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.NativeRendering
                    color: root.primaryText
                }
                MouseArea {
                    objectName: "sharingPrinterRowArea_" + pRow.pName
                    anchors.fill: parent
                    enabled: pRow.isObj && pRow.pName !== ""
                    onClicked: root.printerShareToggled(pRow.pName, !pRow.pShared)
                }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 177
        y: 95
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: qsTr("Users:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 176
        y: 117
        width: 242
        height: 139
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.users
            delegate: Item {
                width: ListView.view.width
                height: 22
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    elide: Text.ElideRight
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: root.primaryText
                }
            }
        }
    }

    Text {
        objectName: "printerSharingErrorLabel"
        visible: root.errorText !== ""
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: 263
        elide: Text.ElideRight
        text: root.errorText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: Theme.color.palette.red
        renderType: Text.NativeRendering
    }
}

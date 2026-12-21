// AccountBeneficiaryPromptSheet.qml — macOS 27.3 Apple Account Legacy Contact / Beneficiary detail sheet
// Nib: AOSUI / AOSUIAccountContactPromptController-view-485x256 (485x256)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 485
    implicitHeight: 256
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string fullName: "FirstName LastName"
    property string emailAddress: "example@icloud.com"
    property string roleHeading: "Account Beneficiary for FirstName"
    property string roleDetail: "Account Beneficiary for FirstName detail"
    signal removeClicked()
    signal viewAccessKeyClicked()
    signal requestAccessClicked()
    signal doneClicked()

    color: isDark ? "#242222" : "#ffffff"

    readonly property color primaryText: isDark ? "#ffffff" : "#000000"
    readonly property color secondaryText: isDark ? "#d1d1d1" : "#3e3e3e"
    readonly property color dividerColor: isDark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnFill: isDark ? "#353333" : "#ebebeb"
    readonly property color btnPress: isDark ? "#454444" : "#dcdcdc"

    // Contact avatar placeholder ring (20, 20, 44×44, 0.5pt rim)
    Rectangle {
        x: 20
        y: 20
        width: 44
        height: 44
        radius: 22
        color: "transparent"
        border.width: 0.5
        border.color: root.isDark ? "#111010" : "#7b7b7b"
    }

    Text {
        x: 74.5
        y: 24.5
        text: root.fullName
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 74.5
        y: 45
        text: root.emailAddress
        color: root.secondaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 20
        y: 75.5
        width: 445
        height: 1
        color: root.dividerColor
    }

    Text {
        x: 20
        y: 94.5
        text: root.roleHeading
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 20
        y: 119
        text: root.roleDetail
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Remove button
    Rectangle {
        x: 20; y: 164; width: 72.5; height: 24; radius: 7
        color: removeArea.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Remove"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { id: removeArea; anchors.fill: parent; onClicked: root.removeClicked() }
    }

    // View Access Key button
    Rectangle {
        x: 206; y: 164; width: 126; height: 24; radius: 7
        color: keyArea.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "View Access Key"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { id: keyArea; anchors.fill: parent; onClicked: root.viewAccessKeyClicked() }
    }

    // Request Access button
    Rectangle {
        x: 344; y: 164; width: 121; height: 24; radius: 7
        color: reqArea.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Request Access"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { id: reqArea; anchors.fill: parent; onClicked: root.requestAccessClicked() }
    }

    Rectangle {
        x: 20
        y: 211.5
        width: 445
        height: 1
        color: root.dividerColor
    }

    // Done button
    Rectangle {
        x: 409; y: 220; width: 56; height: 24; radius: 7
        color: doneArea.pressed ? root.btnPress : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }
        MouseArea { id: doneArea; anchors.fill: parent; onClicked: root.doneClicked() }
    }
}

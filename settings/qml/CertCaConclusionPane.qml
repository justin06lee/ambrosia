import QtQuick
import Ambrosia

// Certificate Assistant CA Creation Conclusion Pane (ConclusionCACreate.nib, 418x325).
// Pixel-matched against macOS 27.3 Golden Gate Certificate Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string headingText: "<DNL: set programmatically>"
    property string bodyText: "To allow users to more easily request certificates from you, email them an invitation by clicking Mail Invitation below. You will receive an email from each user that requests a certificate. The email will contain a Certificate Signing Request (CSR). The CSR initiates the process of issuing the certificate."
    property string statusText: "<DNL: set programmatically>"

    signal showAuthorityClicked()
    signal showCaCertificateClicked()
    signal visitWebSiteClicked()
    signal mailInvitationClicked()
    signal learnMoreClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 15
        y: 11
        width: 388
        height: 16
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 15
        y: 73.5
        width: 390
        height: 70
        text: root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 1.08
        wrapMode: Text.WordWrap
        color: root.textPrimary
        renderType: Text.NativeRendering
    }

    Text {
        x: 15
        y: 154
        width: 388
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    component SmallActionBtn: Rectangle {
        property string label: ""
        signal clicked()
        height: 20
        radius: 5
        color: btnMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    SmallActionBtn {
        x: 15
        y: 229
        width: 158
        label: "Show Certificate Authority"
        onClicked: root.showAuthorityClicked()
    }

    SmallActionBtn {
        x: 245
        y: 229
        width: 158
        label: "Show CA Certificate..."
        onClicked: root.showCaCertificateClicked()
    }

    SmallActionBtn {
        x: 15
        y: 257
        width: 158
        label: "Visit CA Web Site..."
        onClicked: root.visitWebSiteClicked()
    }

    SmallActionBtn {
        x: 245
        y: 258
        width: 158
        label: "Mail Invitation…"
        onClicked: root.mailInvitationClicked()
    }

    SmallActionBtn {
        x: 15
        y: 287
        width: 88.5
        label: "Learn More…"
        onClicked: root.learnMoreClicked()
    }
}

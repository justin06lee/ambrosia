import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string introText: matchNib ? "<DNL: set programmatically>" : "Choose the policy to evaluate the selected certificates against:"
    property int selectedPolicy: 2 // 0=S/MIME, 1=SSL, 2=Generic, 3=Code Signing
    property string emailAddress: ""
    property string hostName: ""
    property bool askHostForCertificates: false

    signal learnMoreRequested()

    readonly property color groundColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"
    readonly property color bodyInk: dark ? "#e5e5e5" : "#242424"
    readonly property color secondaryInk: dark ? "#adadad" : "#8a8a8a"
    readonly property color disabledInk: dark ? "#656464" : "#b9b9b9"
    readonly property color radioOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color radioOnDot: dark ? "#e3e2e2" : "#212121"
    readonly property color chkDisBg: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    width: 418
    height: 336
    implicitWidth: 418
    implicitHeight: 336

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Top intro text (14, 11, 386x54)
    Text {
        x: 16
        y: 11
        width: 384
        text: root.introText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        wrapMode: Text.WordWrap
    }

    // Radio 0: S/MIME (18, 71, 348.5x16)
    Item {
        x: 18
        y: 71
        width: 349
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.selectedPolicy === 0 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.selectedPolicy === 0
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "S/MIME (Secure Multipurpose Internet Mail Exchange)"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectedPolicy = 0
        }
    }

    // Email Address label (47, 95, 81.5x14 align right) + field (133.5, 91, 261.5x22)
    Text {
        x: 47
        y: 95
        width: 81.5
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    Rectangle {
        x: 132.5
        y: 90
        width: 263.5
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.emailAddress
            onTextEdited: root.emailAddress = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryInk
            clip: true
        }
    }

    // Radio 1: SSL (18, 121, 190x16)
    Item {
        x: 18
        y: 121
        width: 190
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.selectedPolicy === 1 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.selectedPolicy === 1
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "SSL (Secure Sockets Layer)"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectedPolicy = 1
        }
    }

    // Disabled checkbox: Ask Host For Certificates (35, 145, 173.5x16)
    Item {
        x: 35
        y: 145
        width: 174
        height: 16
        readonly property bool isEnabled: root.selectedPolicy === 1 && !root.matchNib
        Rectangle {
            width: 16; height: 16; radius: 4
            color: parent.isEnabled
                   ? (root.askHostForCertificates ? root.radioOnBg : root.radioOffBg)
                   : root.chkDisBg
        }
        Text {
            x: 22; y: 0
            text: "Ask Host For Certificates"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: parent.isEnabled ? root.bodyInk : root.disabledInk
        }
        MouseArea {
            anchors.fill: parent
            enabled: parent.isEnabled
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.askHostForCertificates = !root.askHostForCertificates
        }
    }

    // Host Name label (47, 168, 81.5x14 align right) + field (133.5, 164, 261.5x22)
    Text {
        x: 47
        y: 168
        width: 81.5
        height: 14
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Host Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryInk
    }

    Rectangle {
        x: 132.5
        y: 163
        width: 263.5
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.hostName
            onTextEdited: root.hostName = text
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryInk
            clip: true
        }
    }

    // Example caption (137.5, 189, 201x14)
    Text {
        x: 139.5
        y: 189
        width: 201
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "(example: https://www.example.com/)"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
    }

    // Radio 2: Generic (18, 211, 270.5x16)
    Item {
        x: 18
        y: 211
        width: 271
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.selectedPolicy === 2 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.selectedPolicy === 2
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Generic (certificate chain validation only)"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectedPolicy = 2
        }
    }

    // Radio 3: Code Signing (18, 235, 103x16)
    Item {
        x: 18
        y: 235
        width: 103
        height: 16
        Rectangle {
            width: 16; height: 16; radius: 8
            color: root.selectedPolicy === 3 ? root.radioOnBg : root.radioOffBg
            Rectangle {
                visible: root.selectedPolicy === 3
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                color: root.radioOnDot
            }
        }
        Text {
            x: 22; y: 0
            text: "Code Signing"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.bodyInk
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.selectedPolicy = 3
        }
    }

    // Learn More… push button (16, 292, 103x24)
    Rectangle {
        x: 16
        y: 292
        width: 103
        height: 24
        radius: 6
        color: learnMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Learn More…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea {
            id: learnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.learnMoreRequested()
        }
    }
}

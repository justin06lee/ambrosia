import QtQuick
import Ambrosia

// iCloud Private Relay settings sheet (macOS 27.3 ICQInternetPrivacyPrefPaneViewController, 560x520).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool relayEnabled: true
    property bool networkUnsupported: true
    property int locationMode: -1 // -1: unselected (nib default), 0: approximate, 1: broader

    signal toggleRelayRequested()
    signal disableForNetworkRequested()
    signal learnMoreRequested()
    signal accepted()

    implicitWidth: 560
    implicitHeight: 520
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color secondaryInk: root.dark ? "#d2d2d2" : "#404040"
    readonly property color btnBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color radioOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color radioOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color radioDot: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header row
    Text {
        x: 28
        y: 28
        text: root.matchNib
              ? "Porcupine: On"
              : (root.relayEnabled ? "Private Relay: On" : "Private Relay: Off")
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        id: turnOffBtn
        x: 465.5
        y: 24
        width: 74.5
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.relayEnabled ? "Turn Off" : "Turn On"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.relayEnabled = !root.relayEnabled
                root.toggleRelayRequested()
            }
        }
    }

    // Intro paragraph
    Text {
        x: 20
        y: 56
        width: 523
        text: "Turn on iCloud's Internet privacy service to protect your Safari browsing with complete IP masking and web traffic encryption. It even protects you when using apps, preventing ISPs from profiling all your activity."
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Wi-Fi unsupported network warning section
    Item {
        visible: root.networkUnsupported
        x: 20
        y: 118
        width: 523
        height: 202

        Text {
            x: 20
            y: 20
            text: root.matchNib
                  ? "Your current Wi-Fi network does not support Porcupine."
                  : "Your current Wi-Fi network does not support Private Relay."
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Text {
            x: 20
            y: 50
            width: 469
            text: root.matchNib
                  ? "Continue without using Porcupine for Wi-Fi, or choose another netowrk in Wi-Fi settings."
                  : "Continue without using Private Relay for Wi-Fi, or choose another network in Wi-Fi settings."
            color: root.secondaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        Rectangle {
            x: 20
            y: 78
            width: 181
            height: 24
            radius: 6
            color: root.btnBg

            Text {
                anchors.centerIn: parent
                text: "Turn Off For This Network"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.disableForNetworkRequested()
            }
        }

        Text {
            x: 20
            y: 116
            width: 483
            text: "Some website may have issues like showing content for the wrong region or requiring extra steps to sign in."
            color: root.secondaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
        }

        Rectangle {
            x: 20
            y: 158
            width: 92.5
            height: 24
            radius: 6
            color: root.btnBg

            Text {
                anchors.centerIn: parent
                text: "Learn More"
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.learnMoreRequested()
            }
        }
    }

    // IP Address Location section
    Item {
        x: 20
        y: 340
        width: 523
        height: 116

        Text {
            x: 1
            y: 0
            text: "IP Address Location"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Text {
            x: 1
            y: 24
            width: 521
            text: root.matchNib
                  ? "[Default test] Keep using your approximate IP address location so that websites can provide local content in Safari. You can also use a broader location which might affect your content results."
                  : "Keep using your approximate IP address location so that websites can provide local content in Safari. You can also use a broader location which might affect your content results."
            color: root.secondaryInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            lineHeightMode: Text.FixedHeight
            lineHeight: 14
        }

        // Radio 0: Preserve Approximate Location
        Item {
            x: 2
            y: 78
            width: 519
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.locationMode === 0 ? root.radioOnBg : root.radioOffBg

                Rectangle {
                    visible: root.locationMode === 0
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0.5
                text: "Preserve Approximate Location"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.locationMode = 0
            }
        }

        // Radio 1: Use Broader Location
        Item {
            x: 2
            y: 100
            width: 519
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 8
                color: root.locationMode === 1 ? root.radioOnBg : root.radioOffBg

                Rectangle {
                    visible: root.locationMode === 1
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: root.radioDot
                }
            }

            Text {
                x: 22
                y: 0.5
                text: "Use Broader Location"
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 12
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.locationMode = 1
            }
        }
    }

    // Bottom OK button
    Rectangle {
        x: 459
        y: 476
        width: 81
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}

import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AOSUI.framework/AOSUICloudMailViewController.nib (487x278).
Item {
    id: root
    implicitWidth: 487
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string statusText: "On"
    signal turnOffClicked()
    signal optionsClicked()
    signal setUpClicked()
    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color slotFill: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Section 1: iCloud Mail
    Text {
        x: 34; y: 20; width: 73; height: 16
        text: "iCloud Mail:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 113; y: 20; width: 32; height: 16
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 380; y: 14; width: 80; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Turn Off"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.turnOffClicked() }
    }
    Text {
        x: 34; y: 44; width: 333; height: 14
        text: "Send and receive email using your @icloud.com email address."
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 34; y: 60; width: 453; height: 14
        color: root.slotFill
    }

    // Section 2: Custom Email Domain (clipped inside NSBox y=82..140)
    Item {
        x: 34; y: 82; width: 453; height: 58; clip: true
        Text {
            x: 4.5; y: 2; width: 140; height: 16
            text: "Custom Email Domain"
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 343; y: -4; width: 83; height: 24; radius: 6
            color: root.btnFill
            Text {
                anchors.fill: parent; text: "Options..."; color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.optionsClicked() }
        }
        Text {
            x: 4.5; y: 26; width: 430; height: 14
            text: "Use an email address with a custom domain name with your iCloud mail account."
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 4.5; y: 42; width: 448.5; height: 14
            color: root.slotFill
        }
    }

    // Section 3: Signed and Encrypted Email (clipped inside NSBox y=156..214)
    Item {
        x: 34; y: 156; width: 453; height: 58; clip: true
        Text {
            x: 0; y: 2; width: 195; height: 16
            text: "Signed and Encrypted Email"
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 346; y: -4; width: 80; height: 24; radius: 6
            color: root.btnFill
            Text {
                anchors.fill: parent; text: "Set Up"; color: root.inkPrimary
                font.family: Theme.uiFont; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.setUpClicked() }
        }
        Text {
            x: 0; y: 26; width: 255; height: 14
            text: "Digitally sign emails you send with iCloud Mail."
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            x: 0; y: 42; width: 453; height: 14
            color: root.slotFill
        }
    }

    Rectangle {
        x: 404; y: 234; width: 56; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Done"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}

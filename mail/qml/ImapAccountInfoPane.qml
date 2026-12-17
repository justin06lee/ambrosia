import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP/Exchange Account Information pane,
// pixel-matched to macOS 26's EWSIMAPAccountInformationController (296×300 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool canToggleEnable: false
    property bool accountEnabled: false
    property string statusText: ""
    property string accountDescription: ""
    property var emailAddresses: ["Edit Email Addresses…"]
    property int currentEmail: 0
    property var downloadModes: ["", "All", "Recent", "None"]
    property int currentDownloadMode: 0
    property bool useMailDrop: false

    width: 296
    height: 300
    color: dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color inkPrimary: dark ? "#e0e0e0" : "#222222"
    readonly property color inkDisabled: dark ? "#666666" : "#a0a0a0"
    readonly property color ctrlFill: dark ? "#303030" : "#e3e3e3"

    component SmallCheck: Item {
        id: sc
        property bool checked: false
        property bool enabledCtrl: true
        property string label: ""
        signal toggled()
        height: 14
        width: 240

        Rectangle {
            width: 14
            height: 14
            radius: 4
            color: !sc.enabledCtrl
                 ? (root.dark ? "#292929" : "#e9e9e9")
                 : (sc.checked ? (root.dark ? "#3e3e3e" : "#d4d4d4") : (root.dark ? "#343434" : "#dedede"))
            Canvas {
                visible: sc.checked
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = root.dark ? "#e1e1e1" : "#1f1f1f";
                    c.lineWidth = 1.7;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(3.5, 7.5); c.lineTo(6.0, 10.0); c.lineTo(10.8, 4.2);
                    c.stroke();
                }
                Connections {
                    target: root
                    function onDarkChanged() { parent.requestPaint(); }
                }
            }
        }
        Text {
            x: 19
            y: 0
            text: sc.label
            color: sc.enabledCtrl ? root.inkPrimary : root.inkDisabled
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            enabled: sc.enabledCtrl
            onClicked: sc.toggled()
        }
    }

    component SmallPopup: Rectangle {
        id: sp
        property var items: [""]
        property int currentIndex: 0
        signal chosen(int index)
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            x: 7
            width: parent.width - 23
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Canvas {
            x: parent.width - 15
            y: 4
            width: 10
            height: 12
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = root.dark ? "#d8d8d8" : "#262626";
                ctx.lineWidth = 1.3;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(2.5, 4.5); ctx.lineTo(5, 2); ctx.lineTo(7.5, 4.5);
                ctx.moveTo(2.5, 7.5); ctx.lineTo(5, 10); ctx.lineTo(7.5, 7.5);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint(); }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                const next = (sp.currentIndex + 1) % Math.max(1, sp.items.length);
                sp.chosen(next);
            }
        }
    }

    SmallCheck {
        x: 153; y: 20; width: 123
        enabledCtrl: root.canToggleEnable
        checked: root.accountEnabled
        label: "Enable this account"
        onToggled: root.accountEnabled = !root.accountEnabled
    }

    Text {
        x: 145 - implicitWidth; y: 43
        text: "Status:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Text {
        x: 153; y: 43
        text: root.statusText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }

    Text {
        x: 145 - implicitWidth; y: 70
        text: "Description:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    Rectangle {
        x: 152; y: 65; width: 125; height: 24; radius: 5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#333333" : "#d1d1d1"
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountDescription
            onTextEdited: root.accountDescription = text
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
            selectByMouse: true
        }
    }

    Text {
        x: 145 - implicitWidth; y: 99
        text: "Email Address:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    SmallPopup {
        x: 153; y: 96; width: 123
        items: root.emailAddresses
        currentIndex: root.currentEmail
        onChosen: (i) => root.currentEmail = i
    }

    Rectangle {
        x: 20; y: 123.5; width: 256; height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }

    Text {
        x: 145 - implicitWidth; y: 136
        text: "Download Attachments:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    SmallPopup {
        x: 153; y: 133; width: 123
        items: root.downloadModes
        currentIndex: root.currentDownloadMode
        onChosen: (i) => root.currentDownloadMode = i
    }

    SmallCheck {
        x: 20; y: 161; width: 256
        checked: root.useMailDrop
        label: "Send large attachments with Mail Drop"
        onToggled: root.useMailDrop = !root.useMailDrop
    }
}

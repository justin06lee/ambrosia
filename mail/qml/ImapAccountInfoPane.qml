import QtQuick
import Ambrosia

// Mail Settings > Accounts > IMAP/Exchange Account Information pane,
// pixel-matched to macOS 27.3's EWSIMAPAccountInformationController (294×300 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property bool canToggleEnable: true
    property bool accountEnabled: true
    property string statusText: ""
    property string accountDescription: ""
    property var emailAddresses: ["Edit Email Addresses…"]
    property int currentEmail: 0
    property var downloadModes: ["", "All", "Recent", "None"]
    property int currentDownloadMode: 2
    property bool useMailDrop: true

    implicitWidth: 294
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#e5e5e5" : "#303030"
    readonly property color inkDisabled: dark ? "#6f6e6e" : "#9a9a9a"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"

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
                 ? (root.dark ? "#2e2c2c" : "#f3f3f3")
                 : (sc.checked ? (root.dark ? "#434141" : "#dbdbdb") : (root.dark ? "#393838" : "#e6e6e6"))
            Canvas {
                visible: sc.checked
                anchors.fill: parent
                property color tick: root.dark ? "#e3e2e2" : "#212121"
                onTickChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = tick;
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
                if (!ctx) return;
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
        x: 153; y: 20; width: 121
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
        x: 152; y: 65; width: 123; height: 24; radius: 5
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#383636" : "#d9d9d9"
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
        x: 153; y: 96; width: 121
        items: root.emailAddresses
        currentIndex: root.currentEmail
        onChosen: (i) => root.currentEmail = i
    }

    Rectangle {
        x: 12; y: 123.5; width: 270; height: 1
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    Text {
        x: 145 - implicitWidth; y: 136
        text: "Download Attachments:"
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.NativeRendering
    }
    SmallPopup {
        x: 153; y: 133; width: 121
        items: root.downloadModes
        currentIndex: root.currentDownloadMode
        onChosen: (i) => root.currentDownloadMode = i
    }

    SmallCheck {
        x: 20; y: 161; width: 254
        checked: root.useMailDrop
        label: "Send large attachments with Mail Drop"
        onToggled: root.useMailDrop = !root.useMailDrop
    }
}

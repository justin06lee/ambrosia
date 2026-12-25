import QtQuick
import Ambrosia

// Mail Settings ▸ Junk Mail & Blocked tabbed pane, pixel-matched to macOS 27.3
// Mail's PreferencesWindow.storyboardc BlockedPreferences (500×500 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 395
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property int activeTab: 0 // 0 = Junk Mail, 1 = Blocked
    property bool enableJunkFiltering: true
    property bool controlsEnabled: true
    property int arrivalAction: 0 // 0 = leave in Inbox, 1 = move to Junk, 2 = custom
    property bool exemptContacts: true
    property bool exemptPreviousRecipients: true
    property bool exemptFullName: true
    property bool trustHeaders: true
    property bool filterBeforeRules: false
    property bool showSegmentedControl: true

    signal resetClicked()
    signal advancedClicked()
    signal helpClicked()

    readonly property color tabFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color tabBorderOuter: dark ? "#454343" : "#ececec"
    readonly property color tabBorderInner: dark ? "#363434" : "#f4f4f4"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color disInk: dark ? "#6f6e6e" : "#b8b8b8"
    readonly property color enCheckFill: activeControls
        ? (dark ? "#0d7eff" : "#0078fb")
        : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color enCheckMark: activeControls
        ? "#ffffff"
        : (dark ? "#e5e5e5" : "#262626")
    readonly property color enUncheckFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color disCheckedFill: dark ? "#383636" : "#e6e6e6"
    readonly property color disUncheckFill: dark ? "#333131" : "#ececec"
    readonly property color disRadioDot: dark ? "#787777" : "#b8b8b8"
    readonly property color disCheckMark: dark ? "#787777" : "#b8b8b8"
    readonly property color disBtnFill: dark ? "#2f2f2f" : "#f3f3f3"
    readonly property color enBtnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color enBtnInk: dark ? "#e5e5e5" : "#262626"

    component JunkCheckbox: Item {
        property bool checked: false
        property bool enabledControl: true
        property string label: ""
        signal clicked()
        height: 16; width: 340

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 5
            color: parent.enabledControl
                ? (parent.checked ? root.enCheckFill : root.enUncheckFill)
                : (parent.checked ? root.disCheckedFill : root.disUncheckFill)

            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
                property color strokeInk: parent.parent.enabledControl ? root.enCheckMark : root.disCheckMark
                onStrokeInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    if (!ctx) return;
                    ctx.reset();
                    ctx.strokeStyle = strokeInk;
                    ctx.lineWidth = 2.0;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.beginPath();
                    ctx.moveTo(4.0, 8.2);
                    ctx.lineTo(6.8, 11.2);
                    ctx.lineTo(12.2, 4.8);
                    ctx.stroke();
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: parent.enabledControl ? root.checkInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.enabledControl
            cursorShape: parent.enabledControl ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    component JunkRadio: Item {
        property bool selected: false
        property bool enabledControl: true
        property string label: ""
        signal clicked()
        height: 16; width: 380

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 8
            color: parent.enabledControl
                ? (parent.selected ? root.enCheckFill : root.enUncheckFill)
                : (parent.selected ? root.disCheckedFill : root.disUncheckFill)

            Rectangle {
                anchors.centerIn: parent
                width: 6; height: 6; radius: 3
                visible: parent.parent.selected
                color: parent.parent.enabledControl ? root.enCheckMark : root.disRadioDot
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: parent.enabledControl ? root.checkInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            enabled: parent.enabledControl
            cursorShape: parent.enabledControl ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: parent.clicked()
        }
    }

    // Tab box (x=0, y=9, w=500, h=386, r=5, double 0.5pt rim)
    Rectangle {
        x: 0; y: 9; width: root.width; height: root.height - 9; radius: 5
        color: root.tabBorderOuter
        Rectangle {
            anchors.fill: parent; anchors.margins: 0.5; radius: 4.5
            color: root.tabBorderInner
            Rectangle {
                anchors.fill: parent; anchors.margins: 0.5; radius: 4
                color: root.tabFill
            }
        }
    }

    // Segmented tab switcher centered across top rim (x=152.5, y=-0.5, w=195.5, h=20, r=5)
    Rectangle {
        x: 152.5; y: -0.5; width: 195.5; height: 20; radius: 5
        visible: root.showSegmentedControl
        color: root.matchNib ? root.color : (root.dark ? "#303030" : "#e3e3e3")

        Row {
            anchors.fill: parent
            visible: !root.matchNib
            Repeater {
                model: ["Junk Mail", "Blocked"]
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: parent.width / 2; height: parent.height; radius: 5
                    color: root.activeTab === index
                        ? (root.dark ? "#545454" : "#ffffff")
                        : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: root.activeTab === index
                            ? (root.dark ? "#ffffff" : "#1d1d1d")
                            : (root.dark ? "#c8c8c8" : "#444444")
                        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activeTab = index
                    }
                }
            }
        }
    }

    // Junk Mail tab content
    Item {
        anchors.fill: parent
        visible: root.activeTab === 0

        JunkCheckbox {
            x: 43; y: 42; width: 200
            checked: root.enableJunkFiltering
            enabledControl: true
            label: "Enable junk mail filtering"
            onClicked: root.enableJunkFiltering = !root.enableJunkFiltering
        }

        Text {
            x: 43; y: 78.5; height: 16
            text: "When junk mail arrives:"
            color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        JunkRadio {
            x: 55; y: 102
            selected: root.arrivalAction === 0
            enabledControl: root.controlsEnabled
            label: "Mark as junk mail, but leave it in my Inbox"
            onClicked: root.arrivalAction = 0
        }
        JunkRadio {
            x: 55; y: 124
            selected: root.arrivalAction === 1
            enabledControl: root.controlsEnabled
            label: "Move it to the Junk mailbox"
            onClicked: root.arrivalAction = 1
        }
        JunkRadio {
            x: 55; y: 146
            selected: root.arrivalAction === 2
            enabledControl: root.controlsEnabled
            label: "Perform custom actions (Click Advanced to configure)"
            onClicked: root.arrivalAction = 2
        }

        Text {
            x: 43; y: 182.5; height: 16
            text: "The following types of messages are exempt from junk mail filtering:"
            color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        JunkCheckbox {
            x: 55; y: 206
            checked: root.exemptContacts
            enabledControl: root.controlsEnabled
            label: "Sender of message is in my Contacts"
            onClicked: root.exemptContacts = !root.exemptContacts
        }
        JunkCheckbox {
            x: 55; y: 228
            checked: root.exemptPreviousRecipients
            enabledControl: root.controlsEnabled
            label: "Sender of message is in my Previous Recipients"
            onClicked: root.exemptPreviousRecipients = !root.exemptPreviousRecipients
        }
        JunkCheckbox {
            x: 55; y: 250
            checked: root.exemptFullName
            enabledControl: root.controlsEnabled
            label: "Message is addressed using my full name"
            onClicked: root.exemptFullName = !root.exemptFullName
        }

        JunkCheckbox {
            x: 43; y: 286
            checked: root.trustHeaders
            enabledControl: root.controlsEnabled
            label: "Trust junk mail headers in messages"
            onClicked: root.trustHeaders = !root.trustHeaders
        }
        JunkCheckbox {
            x: 43; y: 312
            checked: root.filterBeforeRules
            enabledControl: root.controlsEnabled
            label: "Filter junk mail before applying my rules"
            onClicked: root.filterBeforeRules = !root.filterBeforeRules
        }

        // Reset... button (x=43, y=348, w=69, h=24, r=7)
        Rectangle {
            x: 43; y: 348; width: 69; height: 24; radius: 7
            color: root.controlsEnabled ? root.enBtnFill : root.disBtnFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Reset..."
                color: root.controlsEnabled ? root.enBtnInk : root.disInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; enabled: root.controlsEnabled; onClicked: root.resetClicked() }
        }

        // Advanced... button (x=124, y=348, w=94.5, h=24, r=7)
        Rectangle {
            x: 124; y: 348; width: 94.5; height: 24; radius: 7
            color: root.controlsEnabled ? root.enBtnFill : root.disBtnFill
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: "Advanced..."
                color: root.controlsEnabled ? root.enBtnInk : root.disInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; enabled: root.controlsEnabled; onClicked: root.advancedClicked() }
        }

        // Help (?) circle button (x=457, y=352, 24×24, r=12)
        Rectangle {
            x: 457; y: 352; width: 24; height: 24; radius: 12
            color: root.enBtnFill
            Text {
                anchors.centerIn: parent
                text: "?"
                color: root.enBtnInk
                font.family: Theme.uiFont; font.pixelSize: 15
                font.weight: Font.Medium
                font.variableAxes: ({ opsz: 15 }); renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
        }
    }
}

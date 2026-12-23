import QtQuick
import Ambrosia

// Certificate Assistant Evaluate Certificates pane (EvalCerts2-view-418x325, 418x325pt).
// Measured against macOS 27.3 Certificate Assistant EvalCerts2 in Dark and Light modes.
Item {
    id: root
    implicitWidth: 418
    implicitHeight: 325
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var certificates: []
    property int selectedIndex: -1
    property bool includeKeychainCerts: true
    property string evaluationStatus: ""
    property string certificateStatus: ""

    signal addCertificateRequested()
    signal removeCertificateRequested(int index)
    signal makeLeafRequested(int index)
    signal showCertificateRequested(int index)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color hdrRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#323232" : "#e8e8e8"
    readonly property color hdrDiv: dark ? "#444444" : "#e5e5e5"
    readonly property color hdrText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color checkChecked: dark ? "#434141" : "#dbdbdb"
    readonly property color checkUnchecked: dark ? "#393838" : "#e6e6e6"
    readonly property color checkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color checkText: dark ? "#e0e0e0" : "#242424"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top bordered table well (17, 9, 383x75)
    Rectangle {
        x: 17
        y: 9
        width: 383
        height: 75
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
        clip: true

        Text {
            x: 11
            y: 7
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.hdrText
        }
        Rectangle {
            x: 206.5
            y: 7
            width: 1
            height: 16
            color: root.hdrDiv
        }
        Text {
            x: 213
            y: 7
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Location"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.hdrText
        }
        Rectangle {
            x: 365
            y: 7
            width: 1
            height: 16
            color: root.hdrDiv
        }

        Rectangle {
            x: 1
            y: 28
            width: 381
            height: 1
            color: root.hdrRule
        }
        Rectangle {
            x: 1
            y: 29
            width: 381
            height: 0.5
            color: root.hdrSubRule
        }
    }

    // Square +/- button pair (17, 92, 45x19)
    Item {
        x: 17
        y: 92
        width: 45
        height: 19

        Canvas {
            id: evalPm
            anchors.fill: parent
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                if (isDark) {
                    ctx.fillStyle = "#3b3939"; ctx.fillRect(1, 1, width - 2, 1.5);
                    ctx.fillStyle = "#3c3a3a"; ctx.fillRect(1, 2.5, width - 2, 2);
                    ctx.fillStyle = "#3d3b3b"; ctx.fillRect(1, 4.5, width - 2, 1.5);
                    ctx.fillStyle = "#3e3c3c"; ctx.fillRect(1, 6, width - 2, 1.5);
                    ctx.fillStyle = "#3f3d3d"; ctx.fillRect(1, 7.5, width - 2, 1);
                    ctx.fillStyle = "#3f3e3e"; ctx.fillRect(1, 8.5, width - 2, 1);
                    ctx.fillStyle = "#403f3f"; ctx.fillRect(1, 9.5, width - 2, 2);
                    ctx.fillStyle = "#413f3f"; ctx.fillRect(1, 11.5, width - 2, 1);
                    ctx.fillStyle = "#424040"; ctx.fillRect(1, 12.5, width - 2, 2);
                    ctx.fillStyle = "#434141"; ctx.fillRect(1, 14.5, width - 2, 1);
                    ctx.fillStyle = "#444242"; ctx.fillRect(1, 15.5, width - 2, 2);
                    ctx.fillStyle = "#454343"; ctx.fillRect(1, 17.5, width - 2, 0.5);
                } else {
                    ctx.fillStyle = "#e3e3e3"; ctx.fillRect(1, 1, width - 2, 0.5);
                    ctx.fillStyle = "#e4e4e4"; ctx.fillRect(1, 1.5, width - 2, 0.5);
                    ctx.fillStyle = "#e5e5e5"; ctx.fillRect(1, 2, width - 2, 1);
                    ctx.fillStyle = "#e6e6e6"; ctx.fillRect(1, 3, width - 2, 0.5);
                    ctx.fillStyle = "#e7e7e7"; ctx.fillRect(1, 3.5, width - 2, 1);
                    ctx.fillStyle = "#e9e9e9"; ctx.fillRect(1, 4.5, width - 2, 1);
                    ctx.fillStyle = "#ebebeb"; ctx.fillRect(1, 5.5, width - 2, 1);
                    ctx.fillStyle = "#ececec"; ctx.fillRect(1, 6.5, width - 2, 0.5);
                    ctx.fillStyle = "#ededed"; ctx.fillRect(1, 7, width - 2, 1);
                    ctx.fillStyle = "#efefef"; ctx.fillRect(1, 8, width - 2, 1);
                    ctx.fillStyle = "#f0f0f0"; ctx.fillRect(1, 9, width - 2, 0.5);
                    ctx.fillStyle = "#f1f1f1"; ctx.fillRect(1, 9.5, width - 2, 1.5);
                    ctx.fillStyle = "#f2f2f2"; ctx.fillRect(1, 11, width - 2, 1);
                    ctx.fillStyle = "#f3f3f3"; ctx.fillRect(1, 12, width - 2, 1);
                    ctx.fillStyle = "#f4f4f4"; ctx.fillRect(1, 13, width - 2, 1);
                    ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 14, width - 2, 1.5);
                    ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 15.5, width - 2, 1.5);
                    ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 17, width - 2, 1);
                }
                ctx.fillStyle = isDark ? "#5b5959" : "#afafaf";
                ctx.fillRect(0, 0, width, 1);
                ctx.fillRect(0, height - 1, width, 1);
                ctx.fillRect(0, 0, 1, height);
                ctx.fillRect(width - 1, 0, 1, height);
                ctx.fillStyle = isDark ? "#848383" : "#afafaf";
                ctx.fillRect(23, 1, 1, height - 2);
                ctx.fillStyle = isDark ? "#e3e2e2" : "#2a2a2a";
                // + glyph at center (12, 9.5)
                ctx.fillRect(6.5, 8.75, 11, 1.5);
                ctx.fillRect(11.25, 4, 1.5, 11);
                // - glyph at center (34, 9.5)
                ctx.fillRect(29, 8.75, 10, 1.5);
            }
        }

        MouseArea {
            x: 0; y: 0; width: 23; height: 19
            onClicked: root.addCertificateRequested()
        }
        MouseArea {
            x: 24; y: 0; width: 21; height: 19
            onClicked: root.removeCertificateRequested(root.selectedIndex)
        }
    }

    // Make Leaf button (70, 91.5, 74x20)
    Rectangle {
        x: 70
        y: 91.5
        width: 74
        height: 20
        radius: 5
        color: leafMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Make Leaf"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
        }

        MouseArea {
            id: leafMa
            anchors.fill: parent
            onClicked: root.makeLeafRequested(root.selectedIndex)
        }
    }

    // Show Certificate… button (153, 91.5, 116x20)
    Rectangle {
        x: 153
        y: 91.5
        width: 116
        height: 20
        radius: 5
        color: showMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Show Certificate…"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
        }

        MouseArea {
            id: showMa
            anchors.fill: parent
            onClicked: root.showCertificateRequested(root.selectedIndex)
        }
    }

    // Checkbox: Include certificates from my keychains (18, 123, 14x14)
    Rectangle {
        x: 18
        y: 123
        width: 14
        height: 14
        radius: 4
        color: root.includeKeychainCerts ? root.checkChecked : root.checkUnchecked

        Canvas {
            id: kcChk
            anchors.fill: parent
            visible: root.includeKeychainCerts
            property color glyphColor: root.checkGlyph
            onGlyphColorChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = glyphColor;
                ctx.lineWidth = 1.7;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.2, 7.2);
                ctx.lineTo(5.8, 10.0);
                ctx.lineTo(10.8, 4.0);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 36
        y: 123
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Include certificates from my keychains"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.checkText
    }

    MouseArea {
        x: 18; y: 121; width: 225; height: 18
        onClicked: root.includeKeychainCerts = !root.includeKeychainCerts
    }

    // Bottom chain evaluation scroll well (17, 154, 383x101)
    Rectangle {
        x: 17
        y: 154
        width: 383
        height: 101
        color: root.wellFill
    }

    // Status labels
    Text {
        x: 19
        y: 263
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Evaluation Status:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
    Text {
        x: 122.5
        y: 263
        width: 279.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.evaluationStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
        elide: Text.ElideRight
    }

    Text {
        x: 19
        y: 288
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Certificate Status:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
    Text {
        x: 122.5
        y: 288
        width: 279.5
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.certificateStatus
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
        elide: Text.ElideRight
    }
}

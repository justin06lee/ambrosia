import QtQuick
import QtWebEngine
import Ambrosia
import Music

// Embedded Apple Music streaming view using a persistent QtWebEngine profile
// (~/.local/share/ambrosia/music/apple-music) so your Apple Account sign-in,
// playlists, and library persist across restarts.
Item {
    id: root
    property string targetUrl: "https://music.apple.com/home"

    WebEngineProfile {
        id: amProfile
        storageName: "ambrosia-apple-music"
        offTheRecord: false
        httpUserAgent: "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15"
    }

    // Compact Liquid Glass navigation bar
    Item {
        id: navBar
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: 44

        Row {
            anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
            spacing: 8

            Rectangle {
                width: 28; height: 28; radius: 14
                color: web.canGoBack ? Look.cardFill : "transparent"
                opacity: web.canGoBack ? 1 : 0.35
                Text { anchors.centerIn: parent; text: "‹"; font.pixelSize: 18; color: Look.ink; renderType: Text.NativeRendering }
                MouseArea { anchors.fill: parent; enabled: web.canGoBack; onClicked: web.goBack() }
            }
            Rectangle {
                width: 28; height: 28; radius: 14
                color: web.canGoForward ? Look.cardFill : "transparent"
                opacity: web.canGoForward ? 1 : 0.35
                Text { anchors.centerIn: parent; text: "›"; font.pixelSize: 18; color: Look.ink; renderType: Text.NativeRendering }
                MouseArea { anchors.fill: parent; enabled: web.canGoForward; onClicked: web.goForward() }
            }
            Rectangle {
                width: 28; height: 28; radius: 14
                color: Look.cardFill
                Text { anchors.centerIn: parent; text: web.loading ? "✕" : "↻"; font.pixelSize: 13; color: Look.ink; renderType: Text.NativeRendering }
                MouseArea { anchors.fill: parent; onClicked: web.loading ? web.stop() : web.reload() }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: web.loading ? "Loading Apple Music…" : "Apple Music"
                font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.DemiBold
                color: Look.ink
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            width: openLbl.implicitWidth + 24; height: 26; radius: 13
            color: Look.accent
            Text {
                id: openLbl
                anchors.centerIn: parent
                text: "Sign In / Account"
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.DemiBold
                color: "#ffffff"
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; onClicked: web.url = "https://music.apple.com/login" }
        }

        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1; color: Look.hairline
        }
    }

    WebEngineView {
        id: web
        anchors { left: parent.left; right: parent.right; top: navBar.bottom; bottom: parent.bottom }
        profile: amProfile
        url: root.targetUrl
        backgroundColor: Look.canvas
        settings.playbackRequiresUserGesture: false
        settings.localStorageEnabled: true
        settings.javascriptEnabled: true

        onLoadingChanged: loadRequest => {
            if (loadRequest.status === WebEngineView.LoadSucceededStatus) {
                // Blend Apple Music Web into Ambrosia Music by hiding redundant chrome
                web.runJavaScript(
                    "(function(){var s=document.createElement('style');" +
                    "s.textContent='.web-navigation__native-upsell,.upsell-banner{display:none!important;}';" +
                    "document.head.appendChild(s);})();"
                );
            }
        }
    }
}

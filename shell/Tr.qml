pragma Singleton
import Quickshell
import QtQuick
import "translations_ko.mjs" as Ko
import "translations_ar.mjs" as Ar

// Lightweight catalog lookup for the Quickshell shell (Round AEY), backed by
// translations/ambrosia-shell_{ko,ar}.ts (generated into translations_{ko,ar}.mjs).
Singleton {
    id: tr

    readonly property string localeName: {
        const raw = String(
            Quickshell.env("AMBROSIA_LANG")
            || Quickshell.env("LANGUAGE")
            || Quickshell.env("LC_ALL")
            || Quickshell.env("LC_MESSAGES")
            || Quickshell.env("LANG")
            || Qt.locale().name
            || "en_US"
        ).trim();
        return raw.split(":")[0].split(".")[0].split("@")[0];
    }
    readonly property bool isKorean: /^ko(?:$|[_-])/i.test(localeName)
    readonly property bool isArabic: /^ar(?:$|[_-])/i.test(localeName)
    readonly property bool isRtl: isArabic || Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft

    function t(source) {
        const key = String(source ?? "");
        if (key === "") return key;
        if (isKorean) return Ko.ko[key] ?? key;
        if (isArabic) return Ar.ar[key] ?? key;
        return key;
    }

    function fmt(source) {
        let out = t(source);
        for (let i = 1; i < arguments.length; i++) {
            if (arguments[i] !== undefined)
                out = out.replace("%" + i, String(arguments[i]));
        }
        return out;
    }
}

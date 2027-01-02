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

    function formatTime(date, clock24, showSeconds, showAmPm) {
        const d = date instanceof Date ? date : new Date(date);
        const loc = Qt.locale();
        const h24 = Boolean(clock24);
        const secs = Boolean(showSeconds);
        const ampm = showAmPm === undefined ? true : Boolean(showAmPm);
        if (h24)
            return loc.toString(d, secs ? "HH:mm:ss" : "HH:mm");
        const hm = secs ? "h:mm:ss" : "h:mm";
        if (!ampm)
            return loc.toString(d, hm);
        if (isKorean)
            return loc.toString(d, "AP " + hm);
        return loc.toString(d, hm + "\u202FAP");
    }

    function formatShortDate(date) {
        const d = date instanceof Date ? date : new Date(date);
        const loc = Qt.locale();
        if (isKorean)
            return loc.toString(d, "M월 d일");
        if (isArabic)
            return loc.toString(d, "d MMM");
        return loc.toString(d, "MMM d");
    }

    function formatMenuBarDate(date, showWeekday, showDate) {
        const d = date instanceof Date ? date : new Date(date);
        const loc = Qt.locale();
        const wd = Boolean(showWeekday);
        const dt = Boolean(showDate);
        if (!wd && !dt) return "";
        if (isKorean) {
            if (dt && wd) return loc.toString(d, "M월 d일 (ddd)");
            if (dt) return loc.toString(d, "M월 d일");
            return loc.toString(d, "ddd");
        }
        if (isArabic) {
            if (wd && dt) return loc.toString(d, "ddd d MMM");
            if (dt) return loc.toString(d, "d MMM");
            return loc.toString(d, "ddd");
        }
        const fmtStr = ((wd ? "ddd " : "") + (dt ? "MMM d" : "")).trim();
        return loc.toString(d, fmtStr);
    }

    function formatMenuBarClock(date, clock24, showSeconds, showAmPm, showWeekday, showDate, analog) {
        const datePart = formatMenuBarDate(date, showWeekday, showDate);
        if (analog)
            return datePart;
        const timePart = formatTime(date, clock24, showSeconds, showAmPm);
        return datePart === "" ? timePart : (datePart + "  " + timePart);
    }
}

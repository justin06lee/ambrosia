import QtQuick
import Ambrosia
import ActivityMonitor

// The theme follows the system's appearance and accent (or --appearance).
// Each window holds one, so the theme holds while any window is
// open; none restores the old value when its window goes.
QtObject {
    property Binding dark: Binding {
        target: Theme
        property: "dark"
        value: App.dark
        restoreMode: Binding.RestoreNone
    }
    property Binding accent: Binding {
        // The system accent, as the nearest of Ambrosia's accents.
        target: Theme
        property: "accentName"
        when: App.accent.valid
        restoreMode: Binding.RestoreNone
        value: {
            const want = App.accent;
            let best = "blue", distance = 1e9;
            for (const name of ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"]) {
                const c = Theme.lightColors.accents[name].bg;
                const d = (c.r - want.r) ** 2 + (c.g - want.g) ** 2 + (c.b - want.b) ** 2;
                if (d < distance) { distance = d; best = name; }
            }
            return best;
        }
    }
    property Binding highlight: Binding {
        target: Theme
        property: "highlightName"
        restoreMode: Binding.RestoreNone
        value: App.highlightColor
    }
    property Binding differentiateWithoutColor: Binding {
        target: Theme
        property: "differentiateWithoutColor"
        restoreMode: Binding.RestoreNone
        value: App.differentiateWithoutColor
    }
    property Binding reduceMotion: Binding {
        target: Theme
        property: "reduceMotion"
        restoreMode: Binding.RestoreNone
        value: App.reduceMotion
    }
    property Binding increaseContrast: Binding {
        target: Theme
        property: "increaseContrast"
        restoreMode: Binding.RestoreNone
        value: App.increaseContrast
    }
    property Binding showBorders: Binding {
        target: Theme
        property: "showBorders"
        restoreMode: Binding.RestoreNone
        value: App.showBorders
    }
    property Binding reduceTransparency: Binding {
        target: Theme
        property: "reduceTransparency"
        restoreMode: Binding.RestoreNone
        value: App.reduceTransparency
    }
    property Binding wallpaperTint: Binding {
        target: Theme
        property: "wallpaperTint"
        restoreMode: Binding.RestoreNone
        value: App.wallpaperTint
    }
    property Binding wallpaperColor: Binding {
        target: Theme
        property: "wallpaperColor"
        restoreMode: Binding.RestoreNone
        value: App.wallpaperColor
    }
}

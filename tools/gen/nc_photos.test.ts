import { describe, expect, test } from "bun:test";
// @ts-expect-error pure ESM helper shared with QML
import { cleanPhotoTitle, dailyFeaturedIndex, parseFeaturedPhotos } from "../../shell/nc_photos.mjs";

describe("Notification Center Photos widget", () => {
    test("parses TSV photo scan output into clean titles, dates and file URLs", () => {
        const raw = [
            "1766448000\tPictures\tGolden_Gate-Sunset.jpg\t/home/justin/Pictures/Golden_Gate-Sunset.jpg",
            "1766361600\tImports\tIMG_4021.png\t/home/justin/Pictures/Imports/IMG_4021.png",
            "1766300000\tTrips\t100%_Peak#1?.jpg\t/home/justin/Pictures/Trips/100%_Peak#1?.jpg",
        ].join("\n");
        const items = parseFeaturedPhotos(raw, 12);
        expect(items.length).toBe(3);
        expect(items[0].title).toBe("Golden Gate Sunset");
        expect(items[0].folder).toBe("Pictures");
        expect(items[0].date).toContain("2025");
        expect(items[0].url).toBe("file:///home/justin/Pictures/Golden_Gate-Sunset.jpg");
        expect(items[1].title).toBe("IMG 4021");
        expect(items[2].url).toBe("file:///home/justin/Pictures/Trips/100%25_Peak%231%3F.jpg");
    });

    test("picks a stable deterministic daily featured index within bounds", () => {
        const d1 = new Date(2026, 11, 23);
        const d2 = new Date(2026, 11, 24);
        const idx1 = dailyFeaturedIndex(7, d1);
        const idx1Again = dailyFeaturedIndex(7, d1);
        const idx2 = dailyFeaturedIndex(7, d2);
        expect(idx1).toBe(idx1Again);
        expect(idx1).toBeGreaterThanOrEqual(0);
        expect(idx1).toBeLessThan(7);
        expect(idx2).not.toBe(idx1);
        expect(cleanPhotoTitle("my_trip-01.heic")).toBe("my trip 01");
        // Invalid Date or NaN count must return a finite index in bounds
        expect(dailyFeaturedIndex(Number.NaN, d1)).toBe(0);
        const badIdx = dailyFeaturedIndex(7, new Date("invalid"));
        expect(Number.isInteger(badIdx)).toBe(true);
        expect(badIdx).toBeGreaterThanOrEqual(0);
        expect(badIdx).toBeLessThan(7);
        expect(parseFeaturedPhotos("1766448000\tPic\ta.jpg\t/a.jpg", Number.NaN).length).toBe(1);
    });
});

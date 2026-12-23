import { describe, expect, test } from "bun:test";
// @ts-expect-error pure ESM helper shared with QML
import { applyMarkReadSummary, parseInboxSummary } from "../../shell/nc_mail.mjs";

describe("Notification Center Mail Inbox widget", () => {
    const now = new Date(2026, 11, 23, 14, 30, 0);
    const todayTs = Math.floor(new Date(2026, 11, 23, 9, 5, 0).getTime() / 1000);
    const olderTs = Math.floor(new Date(2026, 11, 20, 18, 0, 0).getTime() / 1000);

    test("filters inbox messages, counts unread, and sorts newest first", () => {
        const sample = JSON.stringify([
            { id: "1", mailbox: "sent", sender: "Me", subject: "Out", read: true, timestamp: todayTs + 100 },
            { id: "2", mailbox: "inbox", sender: "Alice", subject: "Older", preview: "Hello", read: false, timestamp: olderTs },
            { id: "3", mailbox: "inbox", sender: "Bob", subject: "Newest", preview: "Quick   update", read: false, timestamp: todayTs, flagged: true },
            { id: "4", mailbox: "inbox", sender: "Carol", subject: "Read one", preview: "Done", read: true, timestamp: olderTs + 60 },
            { id: "5", mailbox: "trash", sender: "Spam", subject: "Deleted", read: false, timestamp: todayTs + 50 },
        ]);
        const res12 = parseInboxSummary(sample, 2, now, false);
        expect(res12.unreadCount).toBe(2);
        expect(res12.totalCount).toBe(3);
        expect(res12.items.length).toBe(2);
        expect(res12.items[0]?.sender).toBe("Bob");
        expect(res12.items[0]?.when).toBe("9:05 AM");
        expect(res12.items[0]?.preview).toBe("Quick update");
        expect(res12.items[0]?.flagged).toBe(true);
        expect(res12.items[1]?.sender).toBe("Carol");
        expect(res12.items[1]?.when).toBe("Dec 20");

        const res24 = parseInboxSummary(sample, 3, now, true);
        expect(res24.items[0]?.when).toBe("09:05");
        expect(res24.items.length).toBe(3);

        const yestTs = Math.floor(new Date(2026, 11, 22, 11, 0, 0).getTime() / 1000);
        const yestRes = parseInboxSummary(JSON.stringify([{ id: "9", mailbox: "inbox", sender: "Dan", subject: "Hi", read: false, timestamp: yestTs }]), 3, now, false);
        expect(yestRes.items[0]?.when).toBe("Yesterday");
    });

    test("handles empty or invalid JSON gracefully", () => {
        expect(parseInboxSummary("", 3, now, false)).toEqual({ unreadCount: 0, totalCount: 0, items: [] });
        expect(parseInboxSummary("{bad", 3, now, false)).toEqual({ unreadCount: 0, totalCount: 0, items: [] });
        expect(parseInboxSummary("{}", 3, now, false)).toEqual({ unreadCount: 0, totalCount: 0, items: [] });
    });

    test("marks a single inbox message or all inbox messages read optimistically", () => {
        const init = {
            unreadCount: 4,
            totalCount: 5,
            items: [
                { id: "a", sender: "Alice", subject: "One", unread: true },
                { id: "b", sender: "Bob", subject: "Two", unread: true },
                { id: "c", sender: "Carol", subject: "Three", unread: false },
            ],
        };
        const afterOne = applyMarkReadSummary(init, "a");
        expect(afterOne.unreadCount).toBe(3);
        expect(afterOne.items[0]?.unread).toBe(false);
        expect(afterOne.items[1]?.unread).toBe(true);

        const afterAll = applyMarkReadSummary(afterOne, "");
        expect(afterAll.unreadCount).toBe(0);
        expect(afterAll.items.every((m: { unread: boolean }) => !m.unread)).toBe(true);
    });
});

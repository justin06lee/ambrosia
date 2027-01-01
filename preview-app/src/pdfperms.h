#pragma once

#include <QByteArray>
#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QString>
#include <QVariantMap>

#include <cstdint>

// ISO 32000-1 §7.6.3.2 (Table 22) PDF encryption & permission bitmask reader.
// Reads the real /Encrypt dictionary and /P integer from a PDF file instead of
// assuming an open PDF permits everything. When a PDF is encrypted and /P
// cannot be read (e.g. compressed object stream or unreadable file), `known`
// is false and textual labels report "Unknown".
namespace PdfPerms {

struct Permissions {
    bool encrypted = false;
    bool known = false;
    qint32 pMask = -1;
    int revision = 0;

    bool allowPrinting = false;
    bool allowChangeAttributes = false;
    bool allowCopying = false;
    bool allowAnnotating = false;
    bool allowForms = false;
    bool allowAccessibility = false;
    bool allowModifyPages = false;

    static QString labelFor(bool encrypted, bool locked, bool known, bool allowed)
    {
        if (locked)
            return QCoreApplication::translate("Ambrosia", "Locked");
        if (!encrypted)
            return QCoreApplication::translate("Ambrosia", "Allowed");
        if (!known)
            return QCoreApplication::translate("Ambrosia", "Unknown");
        return allowed
            ? QCoreApplication::translate("Ambrosia", "Allowed")
            : QCoreApplication::translate("Ambrosia", "Not Allowed");
    }

    QVariantMap toVariantMap(bool locked = false, bool wasUnlocked = false) const
    {
        QString summary;
        if (!encrypted) {
            summary = QCoreApplication::translate("Ambrosia", "No.");
        } else if (locked) {
            summary = QCoreApplication::translate("Ambrosia", "Yes. Locked with a password.");
        } else if (wasUnlocked) {
            summary = QCoreApplication::translate("Ambrosia", "Yes. Unlocked with the user password.");
        } else {
            summary = QCoreApplication::translate("Ambrosia", "Yes. Encrypted with owner permissions.");
        }
        return {
            {QStringLiteral("encrypted"), encrypted},
            {QStringLiteral("known"), known},
            {QStringLiteral("pMask"), int(pMask)},
            {QStringLiteral("revision"), revision},
            {QStringLiteral("allowPrinting"), allowPrinting},
            {QStringLiteral("allowCopying"), allowCopying},
            {QStringLiteral("allowChangeAttributes"), allowChangeAttributes},
            {QStringLiteral("allowModifyPages"), allowModifyPages},
            {QStringLiteral("allowAnnotating"), allowAnnotating},
            {QStringLiteral("allowAccessibility"), allowAccessibility},
            {QStringLiteral("allowForms"), allowForms},
            {QStringLiteral("printingText"), labelFor(encrypted, locked, known, allowPrinting)},
            {QStringLiteral("copyingText"), labelFor(encrypted, locked, known, allowCopying)},
            {QStringLiteral("summary"), summary},
        };
    }
};

inline QByteArray extractDictAt(const QByteArray &data, int startPos)
{
    const int open = data.indexOf("<<", startPos);
    if (open < 0 || open - startPos > 256)
        return {};
    int depth = 0;
    for (int i = open; i + 1 < data.size() && i - open < 16384; ++i) {
        if (data[i] == '<' && data[i + 1] == '<') {
            ++depth;
            ++i;
        } else if (data[i] == '>' && data[i + 1] == '>') {
            --depth;
            ++i;
            if (depth == 0)
                return data.mid(open, i - open + 1);
        }
    }
    return {};
}

inline Permissions parseBytes(const QByteArray &data, bool hintEncrypted = false)
{
    Permissions out;
    if (data.isEmpty()) {
        out.encrypted = hintEncrypted;
        out.known = false;
        return out;
    }

    // Look for the last /Encrypt entry (trailer / xref stream incremental update).
    const QString latin = QString::fromLatin1(data);
    static const QRegularExpression reIndirect(QStringLiteral("/Encrypt\\s+(\\d+)\\s+(\\d+)\\s+R\\b"));
    static const QRegularExpression reInline(QStringLiteral("/Encrypt\\s*<<"));

    int lastIndirectPos = -1;
    int objNum = -1;
    int objGen = 0;
    {
        auto it = reIndirect.globalMatch(latin);
        while (it.hasNext()) {
            const auto m = it.next();
            lastIndirectPos = int(m.capturedStart());
            objNum = m.captured(1).toInt();
            objGen = m.captured(2).toInt();
        }
    }

    int lastInlinePos = -1;
    {
        auto it = reInline.globalMatch(latin);
        while (it.hasNext()) {
            const auto m = it.next();
            lastInlinePos = int(m.capturedStart());
        }
    }

    const bool hasEncryptEntry = (lastIndirectPos >= 0) || (lastInlinePos >= 0);
    if (!hasEncryptEntry && !hintEncrypted) {
        out.encrypted = false;
        out.known = true;
        out.allowPrinting = true;
        out.allowChangeAttributes = true;
        out.allowCopying = true;
        out.allowAnnotating = true;
        out.allowForms = true;
        out.allowAccessibility = true;
        out.allowModifyPages = true;
        return out;
    }

    out.encrypted = true;
    QByteArray encryptDict;
    if (lastInlinePos > lastIndirectPos) {
        encryptDict = extractDictAt(data, lastInlinePos);
    } else if (lastIndirectPos >= 0 && objNum >= 0) {
        const QRegularExpression reObj(
            QStringLiteral("(?:^|[\\r\\n\\s])%1\\s+%2\\s+obj\\b").arg(objNum).arg(objGen));
        int objStart = -1;
        auto it = reObj.globalMatch(latin);
        while (it.hasNext())
            objStart = int(it.next().capturedEnd());
        if (objStart >= 0)
            encryptDict = extractDictAt(data, objStart);
    }

    if (encryptDict.isEmpty()) {
        out.known = false;
        return out;
    }

    const QString dictStr = QString::fromLatin1(encryptDict);
    static const QRegularExpression reP(QStringLiteral("/P\\s+(-?\\d+)\\b"));
    static const QRegularExpression reR(QStringLiteral("/R\\s+(\\d+)\\b"));
    const auto pm = reP.match(dictStr);
    if (!pm.hasMatch()) {
        out.known = false;
        return out;
    }

    bool ok = false;
    const qint64 parsedP = pm.captured(1).toLongLong(&ok);
    if (!ok) {
        out.known = false;
        return out;
    }

    const uint32_t bits = static_cast<uint32_t>(static_cast<int32_t>(parsedP));
    const auto rm = reR.match(dictStr);
    const int rev = rm.hasMatch() ? rm.captured(1).toInt() : 3;

    out.known = true;
    out.pMask = static_cast<qint32>(bits);
    out.revision = rev;

    // ISO 32000-1 Table 22 (1-based bit numbers):
    // bit 3 (0x0004): print
    // bit 4 (0x0008): modify contents
    // bit 5 (0x0010): copy / extract text & graphics
    // bit 6 (0x0020): add/modify annotations & fill forms
    // bit 9 (0x0100): fill existing form fields (R >= 3)
    // bit 10 (0x0200): extract text/graphics for accessibility (R >= 3)
    // bit 11 (0x0400): assemble document (insert/rotate/delete pages, R >= 3)
    const bool bit3 = (bits & (1u << 2)) != 0;
    const bool bit4 = (bits & (1u << 3)) != 0;
    const bool bit5 = (bits & (1u << 4)) != 0;
    const bool bit6 = (bits & (1u << 5)) != 0;
    const bool bit9 = (bits & (1u << 8)) != 0;
    const bool bit10 = (bits & (1u << 9)) != 0;
    const bool bit11 = (bits & (1u << 10)) != 0;

    out.allowPrinting = bit3;
    out.allowChangeAttributes = bit4;
    out.allowCopying = bit5;
    out.allowAnnotating = bit6;
    out.allowForms = (rev >= 3) ? (bit9 || bit6 || bit4) : (bit6 || bit4);
    out.allowAccessibility = (rev >= 3) ? (bit10 || bit5) : bit5;
    out.allowModifyPages = (rev >= 3) ? (bit11 || bit4) : bit4;
    return out;
}

inline Permissions inspectFile(const QString &path, bool hintEncrypted = false)
{
    QFile file(path);
    if (!QFileInfo(path).isFile() || !file.open(QIODevice::ReadOnly)) {
        Permissions out;
        out.encrypted = hintEncrypted;
        out.known = false;
        return out;
    }
    const qint64 sz = file.size();
    QByteArray data;
    if (sz <= 2 * 1024 * 1024) {
        data = file.read(2 * 1024 * 1024);
    } else {
        // Large PDF: read first 128 KiB + last 256 KiB (covers trailer & /Encrypt object).
        data = file.read(131072);
        file.seek(sz - 262144);
        data.append('\n');
        data.append(file.read(262144));
    }
    return parseBytes(data, hintEncrypted);
}

} // namespace PdfPerms

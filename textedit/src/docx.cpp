#include "docx.h"

#include <QCoreApplication>

#if __has_include(<KZip>)
#include <KArchiveDirectory>
#include <KArchiveFile>
#include <KZip>
#define TEXTEDIT_HAS_KZIP 1
#endif

#include <QBuffer>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSaveFile>
#include <QStringDecoder>
#include <QTemporaryDir>

#include <memory>

namespace
{
// More than this in one document is not read (a zip can lie about its
// uncompressed size, so every entry is streamed with a hard byte cap).
const qint64 XmlPartLimit = 64ll * 1024 * 1024;
const qint64 MediaPartLimit = 128ll * 1024 * 1024;
const qint64 WholeLimit = 256ll * 1024 * 1024;

#ifdef TEXTEDIT_HAS_KZIP
bool readBounded(const KArchiveFile *file, qint64 maxBytes, QByteArray *out)
{
    if (!file || !out || maxBytes <= 0)
        return false;
    std::unique_ptr<QIODevice> dev(file->createDevice());
    if (!dev || !dev->isOpen())
        return false;
    const QByteArray bytes = dev->read(maxBytes + 1);
    if (bytes.size() > maxBytes)
        return false;
    *out = bytes;
    return true;
}

struct Reading {
    QVariantMap *parts;
    QString folder;
    // An OpenDocument text: its pictures are wherever it put them.
    bool open = false;
    qint64 taken = 0;
    int entries = 0;
    bool media = false;
};

bool isPicture(const QString &name)
{
    static const QStringList kinds{QStringLiteral("png"), QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("gif"),
                                   QStringLiteral("tif"), QStringLiteral("tiff"), QStringLiteral("bmp"), QStringLiteral("webp"),
                                   QStringLiteral("svg")};
    return kinds.contains(QFileInfo(name).suffix().toLower());
}

QString textOf(const QByteArray &data)
{
    QStringDecoder decoder(QStringConverter::encodingForData(data).value_or(QStringConverter::Utf8));
    return decoder.decode(data);
}

void walk(const KArchiveDirectory *directory, const QString &under, Reading &reading, int depth = 0)
{
    if (depth > 32 || reading.entries >= 4096)
        return;
    const QStringList names = directory->entries();
    for (const QString &name : names) {
        if (++reading.entries > 4096)
            return;
        if (name.isEmpty() || name == QLatin1String(".") || name == QLatin1String("..")
            || name.contains(QLatin1Char('/')) || name.contains(QLatin1Char('\\')) || name.contains(QChar(0)))
            continue;
        const KArchiveEntry *entry = directory->entry(name);
        if (!entry)
            continue;
        if (entry->isDirectory()) {
            // (What the document was made from says nothing of its text,
            // nor does the small picture an .odt keeps of its first page.)
            if (under.isEmpty() && (name == QLatin1String("customXml") || name == QLatin1String("Thumbnails")))
                continue;
            walk(static_cast<const KArchiveDirectory *>(entry), under + name + QLatin1Char('/'), reading, depth + 1);
            continue;
        }
        const auto *file = static_cast<const KArchiveFile *>(entry);
        if (!file->symLinkTarget().isEmpty() || file->size() < 0)
            continue;
        if (name.endsWith(QLatin1String(".xml"), Qt::CaseInsensitive) || name.endsWith(QLatin1String(".rels"), Qt::CaseInsensitive)) {
            const qint64 allowance = qMin(XmlPartLimit, WholeLimit - reading.taken);
            if (file->size() > allowance || allowance <= 0)
                continue;
            QByteArray bytes;
            if (!readBounded(file, allowance, &bytes))
                continue;
            reading.taken += bytes.size();
            reading.parts->insert(under + name, textOf(bytes));
        } else if ((reading.open ? isPicture(name) : under.endsWith(QLatin1String("media/"))) && !reading.folder.isEmpty()) {
            // By its name alone: nothing in a zip says where on the disk
            // a file of it goes.
            QString normalized = name;
            normalized.remove(QChar(0));
            normalized.replace(QLatin1Char('\\'), QLatin1Char('/'));
            const QString plain = QFileInfo(normalized).fileName();
            if (plain.isEmpty() || plain == QLatin1String(".") || plain == QLatin1String(".."))
                continue;
            const qint64 allowance = qMin(MediaPartLimit, WholeLimit - reading.taken);
            if (file->size() > allowance || allowance <= 0)
                continue;
            QByteArray bytes;
            if (!readBounded(file, allowance, &bytes))
                continue;
            reading.taken += bytes.size();
            const QString outPath = reading.folder + QLatin1Char('/') + plain;
            QFile out(outPath);
            if (out.open(QIODevice::WriteOnly) && out.write(bytes) == bytes.size() && out.flush()) {
                reading.media = true;
            } else {
                out.close();
                QFile::remove(outPath);
            }
        }
    }
}
#endif
}

bool Docx::isZip(const QByteArray &data)
{
    return data.startsWith("PK\x03\x04");
}

bool Docx::read(const QByteArray &data, QVariantMap *parts, QString *media, QString *kind)
{
#ifndef TEXTEDIT_HAS_KZIP
    Q_UNUSED(data);
    Q_UNUSED(parts);
    Q_UNUSED(media);
    Q_UNUSED(kind);
    return false;
#else
    if (!parts || !media || !kind)
        return false;
    QBuffer buffer;
    buffer.setData(data);
    KZip zip(&buffer);
    if (!zip.open(QIODevice::ReadOnly) || !zip.directory())
        return false;
    const KArchiveEntry *contentTypes = zip.directory()->entry(QStringLiteral("[Content_Types].xml"));
    const bool word = contentTypes && contentTypes->isFile();
    bool open = false;
    if (!word) {
        const KArchiveEntry *type = zip.directory()->entry(QStringLiteral("mimetype"));
        const KArchiveEntry *text = zip.directory()->entry(QStringLiteral("content.xml"));
        if (!text || !text->isFile() || !type || !type->isFile() || static_cast<const KArchiveFile *>(type)->size() > 1024)
            return false;
        open = static_cast<const KArchiveFile *>(type)->data().trimmed().startsWith("application/vnd.oasis.opendocument.text");
    }
    if (!word && !open)
        return false;
    *kind = word ? QStringLiteral("docx") : QStringLiteral("odt");
    // The pictures of each document read, for as long as the program
    // runs (the Editor takes their bytes in as it sets the text).
    static QTemporaryDir kept;
    static int count = 0;
    Reading reading{parts, {}, open};
    if (kept.isValid()) {
        const QString folder = kept.filePath(QString::number(++count));
        if (QDir().mkpath(folder))
            reading.folder = folder;
    }
    walk(zip.directory(), QString(), reading);
    *media = reading.media ? reading.folder : QString();
    return true;
#endif
}

QString Docx::write(const QString &target, const QVariantMap &parts, const QList<std::pair<QString, QByteArray>> &files)
{
#ifndef TEXTEDIT_HAS_KZIP
    Q_UNUSED(target);
    Q_UNUSED(parts);
    Q_UNUSED(files);
    return QCoreApplication::translate("Ambrosia", "DOCX/ODT saving requires KArchive.");
#else
    if (target.isEmpty())
        return QCoreApplication::translate("Ambrosia", "It can only be saved in a folder of this computer.");
    // Made whole in memory, then put in its place at once.
    QBuffer buffer;
    {
        KZip zip(&buffer);
        if (!zip.open(QIODevice::WriteOnly))
            return zip.errorString();
        const QDateTime now = QDateTime::currentDateTime();
        bool fine = true;
        // An .odt says what it is in its first entry, kept as it is and
        // with nothing more in its header.
        const QString type = QStringLiteral("mimetype");
        if (parts.contains(type)) {
            zip.setExtraField(KZip::NoExtraField);
            zip.setCompression(KZip::NoCompression);
            fine = zip.writeFile(type, parts.value(type).toString().toUtf8(), 0100644, QString(), QString(), now, now, now);
        }
        zip.setCompression(KZip::DeflateCompression);
        // (The list of the parts' kinds first, as Word writes it:
        // QVariantMap's order has it so.)
        for (auto it = parts.constBegin(); it != parts.constEnd() && fine; ++it) {
            if (it.key() != type)
                fine = zip.writeFile(it.key(), it.value().toString().toUtf8(), 0100644, QString(), QString(), now, now, now);
        }
        for (const auto &file : files) {
            if (!fine)
                break;
            fine = zip.writeFile(file.first, file.second, 0100644, QString(), QString(), now, now, now);
        }
        if (!fine || !zip.close())
            return zip.errorString().isEmpty() ? QCoreApplication::translate("Ambrosia", "The document couldn’t be put together.") : zip.errorString();
    }
    QSaveFile out(target);
    if (!out.open(QIODevice::WriteOnly))
        return out.errorString();
    const QByteArray &payload = buffer.data();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return out.errorString().isEmpty() ? QCoreApplication::translate("Ambrosia", "The document couldn’t be written completely.") : out.errorString();
    }
    if (!out.commit())
        return out.errorString();
    return {};
#endif
}

#pragma once

#include <QByteArray>
#include <QCryptographicHash>
#include <QMessageAuthenticationCode>
#include <QRandomGenerator>
#include <QString>
#include <QStringList>

#include <array>
#include <cstdint>
#include <cstring>

// Self-contained RFC 2898 PBKDF2-HMAC-SHA256 + RFC 8439 ChaCha20-Poly1305 AEAD
// for Notes Locked Notes. Zero external library dependencies; verified against
// RFC 8439 Section 2.8.2 test vectors.
namespace NoteCrypto
{

inline uint32_t loadLe32(const uint8_t *p)
{
    return uint32_t(p[0]) | (uint32_t(p[1]) << 8) | (uint32_t(p[2]) << 16) | (uint32_t(p[3]) << 24);
}

inline void storeLe32(uint8_t *p, uint32_t v)
{
    p[0] = uint8_t(v & 0xffu);
    p[1] = uint8_t((v >> 8) & 0xffu);
    p[2] = uint8_t((v >> 16) & 0xffu);
    p[3] = uint8_t((v >> 24) & 0xffu);
}

inline void storeLe64(uint8_t *p, uint64_t v)
{
    for (int i = 0; i < 8; ++i)
        p[i] = uint8_t((v >> (8 * i)) & 0xffu);
}

inline uint32_t rotl32(uint32_t v, int n)
{
    return (v << n) | (v >> (32 - n));
}

inline void quarterRound(uint32_t &a, uint32_t &b, uint32_t &c, uint32_t &d)
{
    a += b; d ^= a; d = rotl32(d, 16);
    c += d; b ^= c; b = rotl32(b, 12);
    a += b; d ^= a; d = rotl32(d, 8);
    c += d; b ^= c; b = rotl32(b, 7);
}

inline std::array<uint8_t, 64> chacha20Block(const uint8_t key[32], uint32_t counter, const uint8_t nonce[12])
{
    uint32_t state[16] = {
        0x61707865u, 0x3320646eu, 0x79622d32u, 0x6b206574u,
        loadLe32(key + 0), loadLe32(key + 4), loadLe32(key + 8), loadLe32(key + 12),
        loadLe32(key + 16), loadLe32(key + 20), loadLe32(key + 24), loadLe32(key + 28),
        counter,
        loadLe32(nonce + 0), loadLe32(nonce + 4), loadLe32(nonce + 8),
    };
    uint32_t work[16];
    std::memcpy(work, state, sizeof(state));
    for (int i = 0; i < 10; ++i) {
        quarterRound(work[0], work[4], work[8], work[12]);
        quarterRound(work[1], work[5], work[9], work[13]);
        quarterRound(work[2], work[6], work[10], work[14]);
        quarterRound(work[3], work[7], work[11], work[15]);
        quarterRound(work[0], work[5], work[10], work[15]);
        quarterRound(work[1], work[6], work[11], work[12]);
        quarterRound(work[2], work[7], work[8], work[13]);
        quarterRound(work[3], work[4], work[9], work[14]);
    }
    std::array<uint8_t, 64> out{};
    for (int i = 0; i < 16; ++i)
        storeLe32(out.data() + 4 * i, work[i] + state[i]);
    return out;
}

inline QByteArray chacha20Xor(const uint8_t key[32], uint32_t counter, const uint8_t nonce[12], const QByteArray &in)
{
    QByteArray out(in.size(), Qt::Uninitialized);
    const auto *src = reinterpret_cast<const uint8_t *>(in.constData());
    auto *dst = reinterpret_cast<uint8_t *>(out.data());
    qsizetype off = 0;
    while (off < in.size()) {
        const auto block = chacha20Block(key, counter++, nonce);
        const qsizetype take = qMin<qsizetype>(64, in.size() - off);
        for (qsizetype i = 0; i < take; ++i)
            dst[off + i] = src[off + i] ^ block[size_t(i)];
        off += take;
    }
    return out;
}

// RFC 8439 §2.5 Poly1305 (5×26-bit limbs, Donna construction).
inline std::array<uint8_t, 16> poly1305Mac(const uint8_t otk[32], const uint8_t *msg, size_t len)
{
    const uint32_t r0 = (loadLe32(otk + 0)) & 0x3ffffffu;
    const uint32_t r1 = (loadLe32(otk + 3) >> 2) & 0x3ffff03u;
    const uint32_t r2 = (loadLe32(otk + 6) >> 4) & 0x3ffc0ffu;
    const uint32_t r3 = (loadLe32(otk + 9) >> 6) & 0x3f03fffu;
    const uint32_t r4 = (loadLe32(otk + 12) >> 8) & 0x00fffffu;

    const uint32_t s1 = r1 * 5u;
    const uint32_t s2 = r2 * 5u;
    const uint32_t s3 = r3 * 5u;
    const uint32_t s4 = r4 * 5u;

    uint32_t h0 = 0, h1 = 0, h2 = 0, h3 = 0, h4 = 0;

    size_t pos = 0;
    while (pos < len) {
        uint8_t block[17]{};
        const size_t n = (len - pos < 16) ? (len - pos) : 16;
        std::memcpy(block, msg + pos, n);
        block[n] = 1;
        pos += n;

        const uint32_t hibit = (n == 16) ? (1u << 24) : 0u;
        h0 += (loadLe32(block + 0)) & 0x3ffffffu;
        h1 += (loadLe32(block + 3) >> 2) & 0x3ffffffu;
        h2 += (loadLe32(block + 6) >> 4) & 0x3ffffffu;
        h3 += (loadLe32(block + 9) >> 6) & 0x3ffffffu;
        h4 += (loadLe32(block + 12) >> 8) | hibit;

        const uint64_t d0 = uint64_t(h0) * r0 + uint64_t(h1) * s4 + uint64_t(h2) * s3 + uint64_t(h3) * s2 + uint64_t(h4) * s1;
        uint64_t d1 = uint64_t(h0) * r1 + uint64_t(h1) * r0 + uint64_t(h2) * s4 + uint64_t(h3) * s3 + uint64_t(h4) * s2;
        uint64_t d2 = uint64_t(h0) * r2 + uint64_t(h1) * r1 + uint64_t(h2) * r0 + uint64_t(h3) * s4 + uint64_t(h4) * s3;
        uint64_t d3 = uint64_t(h0) * r3 + uint64_t(h1) * r2 + uint64_t(h2) * r1 + uint64_t(h3) * r0 + uint64_t(h4) * s4;
        uint64_t d4 = uint64_t(h0) * r4 + uint64_t(h1) * r3 + uint64_t(h2) * r2 + uint64_t(h3) * r1 + uint64_t(h4) * r0;

        uint32_t c = uint32_t(d0 >> 26); h0 = uint32_t(d0) & 0x3ffffffu;
        d1 += c; c = uint32_t(d1 >> 26); h1 = uint32_t(d1) & 0x3ffffffu;
        d2 += c; c = uint32_t(d2 >> 26); h2 = uint32_t(d2) & 0x3ffffffu;
        d3 += c; c = uint32_t(d3 >> 26); h3 = uint32_t(d3) & 0x3ffffffu;
        d4 += c; c = uint32_t(d4 >> 26); h4 = uint32_t(d4) & 0x3ffffffu;
        h0 += c * 5u; c = h0 >> 26; h0 &= 0x3ffffffu;
        h1 += c;
    }

    uint32_t c = h1 >> 26; h1 &= 0x3ffffffu;
    h2 += c; c = h2 >> 26; h2 &= 0x3ffffffu;
    h3 += c; c = h3 >> 26; h3 &= 0x3ffffffu;
    h4 += c; c = h4 >> 26; h4 &= 0x3ffffffu;
    h0 += c * 5u; c = h0 >> 26; h0 &= 0x3ffffffu;
    h1 += c;

    uint32_t g0 = h0 + 5u; c = g0 >> 26; g0 &= 0x3ffffffu;
    uint32_t g1 = h1 + c; c = g1 >> 26; g1 &= 0x3ffffffu;
    uint32_t g2 = h2 + c; c = g2 >> 26; g2 &= 0x3ffffffu;
    uint32_t g3 = h3 + c; c = g3 >> 26; g3 &= 0x3ffffffu;
    uint32_t g4 = h4 + c - (1u << 26);

    const uint32_t mask = (g4 >> 31) - 1u;
    g0 &= mask; g1 &= mask; g2 &= mask; g3 &= mask; g4 &= mask;
    const uint32_t nmask = ~mask;
    h0 = (h0 & nmask) | g0;
    h1 = (h1 & nmask) | g1;
    h2 = (h2 & nmask) | g2;
    h3 = (h3 & nmask) | g3;
    h4 = (h4 & nmask) | g4;

    uint64_t f = uint64_t(h0 | (h1 << 26)) + loadLe32(otk + 16);
    uint32_t t0 = uint32_t(f);
    f = (f >> 32) + uint64_t((h1 >> 6) | (h2 << 20)) + loadLe32(otk + 20);
    uint32_t t1 = uint32_t(f);
    f = (f >> 32) + uint64_t((h2 >> 12) | (h3 << 14)) + loadLe32(otk + 24);
    uint32_t t2 = uint32_t(f);
    f = (f >> 32) + uint64_t((h3 >> 18) | (h4 << 8)) + loadLe32(otk + 28);
    uint32_t t3 = uint32_t(f);

    std::array<uint8_t, 16> tag{};
    storeLe32(tag.data() + 0, t0);
    storeLe32(tag.data() + 4, t1);
    storeLe32(tag.data() + 8, t2);
    storeLe32(tag.data() + 12, t3);
    return tag;
}

inline void secureZero(void *ptr, size_t n)
{
    volatile uint8_t *p = static_cast<volatile uint8_t *>(ptr);
    while (n--)
        *p++ = 0;
}

inline std::array<uint8_t, 16> aeadTag(const uint8_t key[32], const uint8_t nonce[12], const QByteArray &aad, const QByteArray &ct)
{
    auto otkBlock = chacha20Block(key, 0, nonce);
    QByteArray macData;
    const qsizetype aadPad = (16 - (aad.size() % 16)) % 16;
    const qsizetype ctPad = (16 - (ct.size() % 16)) % 16;
    macData.reserve(aad.size() + aadPad + ct.size() + ctPad + 16);
    macData.append(aad);
    if (aadPad > 0)
        macData.append(aadPad, '\0');
    macData.append(ct);
    if (ctPad > 0)
        macData.append(ctPad, '\0');
    uint8_t lens[16];
    storeLe64(lens, uint64_t(aad.size()));
    storeLe64(lens + 8, uint64_t(ct.size()));
    macData.append(reinterpret_cast<const char *>(lens), 16);
    const auto tag = poly1305Mac(otkBlock.data(), reinterpret_cast<const uint8_t *>(macData.constData()), size_t(macData.size()));
    secureZero(otkBlock.data(), otkBlock.size());
    return tag;
}

inline QByteArray aeadEncrypt(const uint8_t key[32], const uint8_t nonce[12], const QByteArray &aad, const QByteArray &pt, std::array<uint8_t, 16> &tagOut)
{
    QByteArray ct = chacha20Xor(key, 1, nonce, pt);
    tagOut = aeadTag(key, nonce, aad, ct);
    return ct;
}

inline bool aeadDecrypt(const uint8_t key[32], const uint8_t nonce[12], const QByteArray &aad, const QByteArray &ct, const uint8_t tag[16], QByteArray &ptOut)
{
    const auto expected = aeadTag(key, nonce, aad, ct);
    uint8_t diff = 0;
    for (size_t i = 0; i < 16; ++i)
        diff |= expected[i] ^ tag[i];
    if (diff != 0)
        return false;
    ptOut = chacha20Xor(key, 1, nonce, ct);
    return true;
}

inline std::array<uint8_t, 32> pbkdf2Sha256(const QByteArray &password, const QByteArray &salt, int iterations)
{
    QByteArray u = salt;
    u.append('\0');
    u.append('\0');
    u.append('\0');
    u.append('\x01');
    u = QMessageAuthenticationCode::hash(u, password, QCryptographicHash::Sha256);
    std::array<uint8_t, 32> out{};
    std::memcpy(out.data(), u.constData(), 32);
    for (int i = 1; i < iterations; ++i) {
        u = QMessageAuthenticationCode::hash(u, password, QCryptographicHash::Sha256);
        const auto *bytes = reinterpret_cast<const uint8_t *>(u.constData());
        for (size_t k = 0; k < 32; ++k)
            out[k] ^= bytes[k];
    }
    secureZero(u.data(), size_t(u.size()));
    return out;
}

inline QByteArray randomBytes(int n)
{
    QByteArray out(n, Qt::Uninitialized);
    auto *p = reinterpret_cast<uint8_t *>(out.data());
    auto *rng = QRandomGenerator::system();
    for (int i = 0; i < n; ++i)
        p[i] = uint8_t(rng->generate() & 0xffu);
    return out;
}

inline QString encryptNote(const QString &plaintext, const QString &password, int iterations = 100000)
{
    if (password.isEmpty() || iterations < 1 || iterations > 1000000)
        return {};
    const QByteArray salt = randomBytes(16);
    const QByteArray nonce = randomBytes(12);
    QByteArray passBytes = password.toUtf8();
    auto key = pbkdf2Sha256(passBytes, salt, iterations);
    secureZero(passBytes.data(), size_t(passBytes.size()));
    const QByteArray aad = QByteArrayLiteral("ambrosia-notes-v1");
    std::array<uint8_t, 16> tag{};
    QByteArray ptBytes = plaintext.toUtf8();
    const QByteArray ct = aeadEncrypt(key.data(), reinterpret_cast<const uint8_t *>(nonce.constData()), aad, ptBytes, tag);
    secureZero(key.data(), key.size());
    secureZero(ptBytes.data(), size_t(ptBytes.size()));
    const QByteArray tagBytes(reinterpret_cast<const char *>(tag.data()), 16);
    return QStringLiteral("v1:%1:%2:%3:%4")
        .arg(QString::fromLatin1(salt.toBase64()),
             QString::fromLatin1(nonce.toBase64()),
             QString::fromLatin1(ct.toBase64()),
             QString::fromLatin1(tagBytes.toBase64()));
}

inline bool decryptNote(const QString &encoded, const QString &password, QString *plaintextOut, int iterations = 100000)
{
    if (password.isEmpty() || iterations < 1 || iterations > 1000000 || encoded.size() > (16 << 20))
        return false;
    const QStringList parts = encoded.trimmed().split(QLatin1Char(':'));
    if (parts.size() != 5 || parts[0] != QLatin1String("v1"))
        return false;
    const QByteArray salt = QByteArray::fromBase64(parts[1].toLatin1());
    const QByteArray nonce = QByteArray::fromBase64(parts[2].toLatin1());
    const QByteArray ct = QByteArray::fromBase64(parts[3].toLatin1());
    const QByteArray tag = QByteArray::fromBase64(parts[4].toLatin1());
    if (salt.size() != 16 || nonce.size() != 12 || tag.size() != 16)
        return false;
    QByteArray passBytes = password.toUtf8();
    auto key = pbkdf2Sha256(passBytes, salt, iterations);
    secureZero(passBytes.data(), size_t(passBytes.size()));
    const QByteArray aad = QByteArrayLiteral("ambrosia-notes-v1");
    QByteArray pt;
    const bool ok = aeadDecrypt(key.data(), reinterpret_cast<const uint8_t *>(nonce.constData()), aad, ct,
                                reinterpret_cast<const uint8_t *>(tag.constData()), pt);
    secureZero(key.data(), key.size());
    if (!ok)
        return false;
    if (plaintextOut)
        *plaintextOut = QString::fromUtf8(pt);
    secureZero(pt.data(), size_t(pt.size()));
    return true;
}

} // namespace NoteCrypto

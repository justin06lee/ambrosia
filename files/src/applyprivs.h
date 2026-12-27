#pragma once

#include <atomic>
#include <cerrno>
#include <cstdint>
#include <dirent.h>
#include <fcntl.h>
#include <functional>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <unordered_set>
#include <vector>

namespace ambrosia::files {

struct ApplyPrivsResult {
    int updated = 0;
    int failed = 0;
    bool ok = false;
    bool cancelled = false;
};

// Computes the POSIX mode for an enclosed file or subdirectory given the
// parent folder's mode. Mirrors ItemInfo::setPrivilege: copies owner/group/
// other read & write bits; for directories sets each class's execute bit iff
// that class has read or write; for regular files preserves existing execute
// bits only for classes that have read or write (dropping +x on No Access).
inline mode_t computeEnclosedMode(mode_t folderMode, mode_t childMode, bool isDir)
{
    const bool uR = (folderMode & S_IRUSR) != 0;
    const bool uW = (folderMode & S_IWUSR) != 0;
    const bool gR = (folderMode & S_IRGRP) != 0;
    const bool gW = (folderMode & S_IWGRP) != 0;
    const bool oR = (folderMode & S_IROTH) != 0;
    const bool oW = (folderMode & S_IWOTH) != 0;

    mode_t out = childMode & 07000;
    if (uR) out |= S_IRUSR;
    if (uW) out |= S_IWUSR;
    if (gR) out |= S_IRGRP;
    if (gW) out |= S_IWGRP;
    if (oR) out |= S_IROTH;
    if (oW) out |= S_IWOTH;

    if (isDir) {
        if (uR || uW) out |= S_IXUSR;
        if (gR || gW) out |= S_IXGRP;
        if (oR || oW) out |= S_IXOTH;
    } else {
        if (uR || uW) out |= (childMode & S_IXUSR);
        if (gR || gW) out |= (childMode & S_IXGRP);
        if (oR || oW) out |= (childMode & S_IXOTH);
    }
    return out;
}

namespace detail {

inline bool chmodFileAtNoFollow(int dirFd, const char *name, mode_t next)
{
#ifdef __APPLE__
    return ::fchmodat(dirFd, name, next, AT_SYMLINK_NOFOLLOW) == 0;
#else
    int cfd = ::openat(dirFd, name, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC);
    bool viaOPath = false;
    if (cfd < 0 && (errno == EACCES || errno == EPERM)) {
#ifdef O_PATH
        cfd = ::openat(dirFd, name, O_PATH | O_NOFOLLOW | O_CLOEXEC);
        viaOPath = (cfd >= 0);
#endif
    }
    if (cfd < 0)
        return false;
    struct stat cst;
    bool ok = false;
    if (::fstat(cfd, &cst) == 0 && S_ISREG(cst.st_mode)) {
        if (!viaOPath) {
            ok = (::fchmod(cfd, next) == 0);
        } else {
            // Pinning via O_PATH guarantees the inode cannot be swapped to a symlink.
            const std::string procFd = "/proc/self/fd/" + std::to_string(cfd);
            ok = (::chmod(procFd.c_str(), next) == 0);
        }
    }
    ::close(cfd);
    return ok;
#endif
}

inline int countEnclosedFd(
    int dirFd,
    dev_t rootDev,
    std::unordered_set<uint64_t> &seenDirs,
    const std::atomic<bool> *cancel,
    bool &cancelled)
{
    int dupFd = ::fcntl(dirFd, F_DUPFD_CLOEXEC, 0);
    if (dupFd < 0)
        return 0;
    DIR *d = ::fdopendir(dupFd);
    if (!d) {
        ::close(dupFd);
        return 0;
    }
    ::rewinddir(d);
    int total = 0;
    while (const dirent *e = ::readdir(d)) {
        if (cancel && cancel->load()) {
            cancelled = true;
            break;
        }
        if (e->d_name[0] == '.' && (e->d_name[1] == '\0' || (e->d_name[1] == '.' && e->d_name[2] == '\0')))
            continue;
        struct stat st;
        if (::fstatat(dirFd, e->d_name, &st, AT_SYMLINK_NOFOLLOW) != 0)
            continue;
        if (S_ISLNK(st.st_mode))
            continue;
        if (S_ISDIR(st.st_mode)) {
            if (st.st_dev != rootDev)
                continue;
            ++total;
            int subFd = ::openat(dirFd, e->d_name, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
            if (subFd < 0)
                continue;
            struct stat subSt;
            if (::fstat(subFd, &subSt) == 0 && subSt.st_dev == rootDev && seenDirs.insert(uint64_t(subSt.st_ino)).second) {
                total += countEnclosedFd(subFd, rootDev, seenDirs, cancel, cancelled);
            }
            ::close(subFd);
        } else if (S_ISREG(st.st_mode)) {
            ++total;
        }
    }
    ::closedir(d);
    return total;
}

inline void applyEnclosedFd(
    int dirFd,
    mode_t folderMode,
    dev_t rootDev,
    std::unordered_set<uint64_t> &seenDirs,
    const std::atomic<bool> *cancel,
    int &done,
    int total,
    const std::function<void(int, int)> &onProgress,
    ApplyPrivsResult &res)
{
    int dupFd = ::fcntl(dirFd, F_DUPFD_CLOEXEC, 0);
    if (dupFd < 0) {
        ++res.failed;
        return;
    }
    DIR *d = ::fdopendir(dupFd);
    if (!d) {
        ::close(dupFd);
        ++res.failed;
        return;
    }
    ::rewinddir(d);
    std::vector<std::string> names;
    while (const dirent *e = ::readdir(d)) {
        if (cancel && cancel->load()) {
            res.cancelled = true;
            ::closedir(d);
            return;
        }
        if (e->d_name[0] == '.' && (e->d_name[1] == '\0' || (e->d_name[1] == '.' && e->d_name[2] == '\0')))
            continue;
        names.emplace_back(e->d_name);
    }
    ::closedir(d);

    for (const std::string &name : names) {
        if (cancel && cancel->load()) {
            res.cancelled = true;
            return;
        }
        struct stat st;
        if (::fstatat(dirFd, name.c_str(), &st, AT_SYMLINK_NOFOLLOW) != 0) {
            ++res.failed;
            continue;
        }
        if (S_ISLNK(st.st_mode))
            continue; // never chmod or follow symlinks
        if (S_ISDIR(st.st_mode)) {
            if (st.st_dev != rootDev)
                continue; // stay on same filesystem
            int subFd = ::openat(dirFd, name.c_str(), O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
            if (subFd < 0) {
                // Count unopenable folders as failed (never silently skip).
                ++res.failed;
                ++done;
                if (onProgress)
                    onProgress(done, total);
                continue;
            }
            struct stat subSt;
            if (::fstat(subFd, &subSt) != 0 || subSt.st_dev != rootDev || !S_ISDIR(subSt.st_mode)) {
                ::close(subFd);
                ++res.failed;
                ++done;
                if (onProgress)
                    onProgress(done, total);
                continue;
            }
            if (seenDirs.insert(uint64_t(subSt.st_ino)).second) {
                // Recurse first (post-order) so revoking subdir perms does not block children.
                applyEnclosedFd(subFd, folderMode, rootDev, seenDirs, cancel, done, total, onProgress, res);
                if (res.cancelled) {
                    ::close(subFd);
                    return;
                }
            }
            const mode_t next = computeEnclosedMode(folderMode, subSt.st_mode, true);
            if (::fchmod(subFd, next) == 0)
                ++res.updated;
            else
                ++res.failed;
            ::close(subFd);
            ++done;
            if (onProgress)
                onProgress(done, total);
        } else if (S_ISREG(st.st_mode)) {
            const mode_t next = computeEnclosedMode(folderMode, st.st_mode, false);
            if (chmodFileAtNoFollow(dirFd, name.c_str(), next))
                ++res.updated;
            else
                ++res.failed;
            ++done;
            if (onProgress)
                onProgress(done, total);
        }
    }
}

} // namespace detail

// Recursively applies `rootPath`'s POSIX owner/group/other permissions to all
// enclosed regular files and subdirectories on the same filesystem using
// directory-fd traversal (`openat(..., O_NOFOLLOW)` + `fchmod`/`fchmodat`),
// preventing TOCTOU symlink-swap races. Unopenable folders are counted in
// `res.failed`. Safe to run on a worker thread.
inline ApplyPrivsResult applyPermissionsToEnclosed(
    const std::string &rootPath,
    const std::atomic<bool> *cancel = nullptr,
    const std::function<void(int done, int total)> &onProgress = {})
{
    ApplyPrivsResult res;
    if (rootPath.empty())
        return res;

    int rootFd = ::open(rootPath.c_str(), O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
    if (rootFd < 0)
        return res;
    struct stat rootSt;
    if (::fstat(rootFd, &rootSt) != 0 || !S_ISDIR(rootSt.st_mode)) {
        ::close(rootFd);
        return res;
    }

    const mode_t folderMode = rootSt.st_mode & 07777;
    const dev_t rootDev = rootSt.st_dev;

    std::unordered_set<uint64_t> countSeen{uint64_t(rootSt.st_ino)};
    bool cancelled = false;
    const int total = detail::countEnclosedFd(rootFd, rootDev, countSeen, cancel, cancelled);
    if (cancelled) {
        ::close(rootFd);
        res.cancelled = true;
        return res;
    }

    int done = 0;
    if (onProgress)
        onProgress(0, total);

    std::unordered_set<uint64_t> applySeen{uint64_t(rootSt.st_ino)};
    detail::applyEnclosedFd(rootFd, folderMode, rootDev, applySeen, cancel, done, total, onProgress, res);
    ::close(rootFd);

    if (!res.cancelled)
        res.ok = true;
    return res;
}

} // namespace ambrosia::files

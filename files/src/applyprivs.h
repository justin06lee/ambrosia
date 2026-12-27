#pragma once

#include <atomic>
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
// bits so scripts keep +x and plain files do not become executable.
inline mode_t computeEnclosedMode(mode_t folderMode, mode_t childMode, bool isDir)
{
    const bool uR = (folderMode & S_IRUSR) != 0;
    const bool uW = (folderMode & S_IWUSR) != 0;
    const bool gR = (folderMode & S_IRGRP) != 0;
    const bool gW = (folderMode & S_IWGRP) != 0;
    const bool oR = (folderMode & S_IROTH) != 0;
    const bool oW = (folderMode & S_IWOTH) != 0;

    mode_t out = childMode & 07000; // preserve special bits if any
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

// Recursively applies `rootPath`'s POSIX owner/group/other permissions to all
// enclosed regular files and subdirectories on the same filesystem.
// Never follows symlinks, never crosses mount points, and chmods directories
// deepest-first (post-order) so revoking parent access does not block updating
// children. Safe to run on a worker thread.
inline ApplyPrivsResult applyPermissionsToEnclosed(
    const std::string &rootPath,
    const std::atomic<bool> *cancel = nullptr,
    const std::function<void(int done, int total)> &onProgress = {})
{
    ApplyPrivsResult res;
    if (rootPath.empty())
        return res;

    struct stat rootSt;
    if (::lstat(rootPath.c_str(), &rootSt) != 0 || !S_ISDIR(rootSt.st_mode))
        return res;

    const mode_t folderMode = rootSt.st_mode & 07777;
    const dev_t rootDev = rootSt.st_dev;

    struct Entry {
        std::string path;
        bool isDir = false;
    };
    std::vector<Entry> files;
    std::vector<Entry> subdirs;
    std::vector<std::string> stack{rootPath};
    std::unordered_set<uint64_t> seenDirs;

    while (!stack.empty()) {
        if (cancel && cancel->load()) {
            res.cancelled = true;
            return res;
        }
        const std::string dir = std::move(stack.back());
        stack.pop_back();

        int fd = ::open(dir.c_str(), O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
        if (fd < 0)
            continue;
        struct stat dirSt;
        if (::fstat(fd, &dirSt) != 0 || dirSt.st_dev != rootDev || !seenDirs.insert(uint64_t(dirSt.st_ino)).second) {
            ::close(fd);
            continue;
        }
        DIR *d = ::fdopendir(fd);
        if (!d) {
            ::close(fd);
            continue;
        }
        while (const dirent *e = ::readdir(d)) {
            if (cancel && cancel->load()) {
                ::closedir(d);
                res.cancelled = true;
                return res;
            }
            if (e->d_name[0] == '.' && (e->d_name[1] == '\0' || (e->d_name[1] == '.' && e->d_name[2] == '\0')))
                continue;
            struct stat st;
            if (::fstatat(fd, e->d_name, &st, AT_SYMLINK_NOFOLLOW) != 0) {
                ++res.failed;
                continue;
            }
            if (S_ISLNK(st.st_mode))
                continue; // never chmod symlinks or follow them
            const std::string child = dir == "/" ? ("/" + std::string(e->d_name)) : (dir + "/" + std::string(e->d_name));
            if (S_ISDIR(st.st_mode)) {
                if (st.st_dev != rootDev)
                    continue; // stay on the same filesystem
                subdirs.push_back({child, true});
                stack.push_back(child);
            } else if (S_ISREG(st.st_mode)) {
                files.push_back({child, false});
            }
        }
        ::closedir(d);
    }

    const int total = int(files.size() + subdirs.size());
    int done = 0;
    if (onProgress)
        onProgress(0, total);

    auto applyOne = [&](const Entry &item) -> bool {
        if (cancel && cancel->load()) {
            res.cancelled = true;
            return false;
        }
        struct stat st;
        if (::lstat(item.path.c_str(), &st) != 0 || S_ISLNK(st.st_mode)
            || (item.isDir ? !S_ISDIR(st.st_mode) : !S_ISREG(st.st_mode))) {
            ++res.failed;
        } else {
            const mode_t next = computeEnclosedMode(folderMode, st.st_mode, item.isDir);
            if (::chmod(item.path.c_str(), next) == 0)
                ++res.updated;
            else
                ++res.failed;
        }
        ++done;
        if (onProgress)
            onProgress(done, total);
        return true;
    };

    // Files first, then subdirectories in reverse discovery order (deepest first).
    for (const Entry &f : files) {
        if (!applyOne(f))
            return res;
    }
    for (auto it = subdirs.rbegin(); it != subdirs.rend(); ++it) {
        if (!applyOne(*it))
            return res;
    }

    res.ok = true;
    return res;
}

} // namespace ambrosia::files

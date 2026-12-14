// Files on every platform but HTML5
#if !defined(__EMSCRIPTEN__)
#include "sq_core.h"

#include <algorithm>
#include <cerrno>
#include <cstdio>

#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#if defined(__ANDROID__)
#include <android/asset_manager_jni.h>
#endif
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#endif

#if defined(__ANDROID__)
JavaVM* gmsqliteJavaVm(); // tools/patch_android_vm.py puts it into the generated JNI file
#endif

namespace gmsqlite
{

Folders& folders()
{
    static Folders* f = new Folders();
    return *f;
}

const char* vfsName() { return nullptr; }

bool isAbsolute(std::string_view n) { return !n.empty() && (n[0] == '/' || n[0] == '\\' || (n.size() > 1 && n[1] == ':')); }

std::string savePath(std::string_view name) { return isAbsolute(name) ? std::string(name) : folders().save + std::string(name); }

std::string includedPath(std::string_view name)
{
    if (isAbsolute(name))
        return fileExists(std::string(name)) ? std::string(name) : std::string();
    if (folders().included.empty())
        return {};
    std::string n(name);
    if (fileExists(folders().included + n))
        return folders().included + n;
    // GameMaker writes included files with small letters on Linux and macOS
    std::transform(n.begin(), n.end(), n.begin(), [](char c) { return c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c; });
    if (fileExists(folders().included + n))
        return folders().included + n;
    return {};
}

bool includedNeedsGame()
{
#if defined(__ANDROID__)
    return true; // they are inside the APK
#else
    return false;
#endif
}

#if defined(__ANDROID__)
bool includedFromApk(std::string_view name, std::vector<unsigned char>& out)
{
    // GameMaker's own functions can't do this: they give the file of the save area when both have the name, also with "assets/" in front
    JNIEnv* e = nullptr;
    JavaVM* vm = gmsqliteJavaVm();
    if (!vm || vm->GetEnv(reinterpret_cast<void**>(&e), JNI_VERSION_1_6) != JNI_OK || e->PushLocalFrame(8) != 0)
        return false;
    const auto failed = [e] {
        if (!e->ExceptionCheck())
            return false;
        e->ExceptionClear();
        return true;
    };
    jobject manager = nullptr;
    const jclass runner = e->FindClass("com/yoyogames/runner/RunnerJNILib");
    const jmethodID context = failed() ? nullptr : e->GetStaticMethodID(runner, "GetApplicationContext", "()Landroid/content/Context;");
    const jobject game = failed() || !context ? nullptr : e->CallStaticObjectMethod(runner, context);
    if (!failed() && game)
    {
        const jmethodID assets = e->GetMethodID(e->GetObjectClass(game), "getAssets", "()Landroid/content/res/AssetManager;");
        manager = failed() ? nullptr : e->CallObjectMethod(game, assets);
        if (failed())
            manager = nullptr;
    }
    bool ok = false;
    if (AAssetManager* m = manager ? AAssetManager_fromJava(e, manager) : nullptr)
    {
        std::string n(name);
        AAsset* a = AAssetManager_open(m, n.c_str(), AASSET_MODE_STREAMING);
        if (!a) // GameMaker writes included files with small letters
        {
            std::transform(n.begin(), n.end(), n.begin(), [](char c) { return c >= 'A' && c <= 'Z' ? static_cast<char>(c + 32) : c; });
            a = AAssetManager_open(m, n.c_str(), AASSET_MODE_STREAMING);
        }
        if (a)
        {
            out.resize(static_cast<std::size_t>(AAsset_getLength64(a)));
            std::size_t at = 0;
            for (int got = 1; at < out.size() && got > 0; at += got > 0 ? static_cast<std::size_t>(got) : 0)
                got = AAsset_read(a, out.data() + at, std::min<std::size_t>(out.size() - at, 1 << 20));
            ok = at == out.size();
            AAsset_close(a);
        }
    }
    e->PopLocalFrame(nullptr);
    return ok;
}
#else
bool includedFromApk(std::string_view, std::vector<unsigned char>&) { return false; }
#endif

#if defined(_WIN32)

namespace
{
std::wstring wide(const std::string& t)
{
    std::wstring w(static_cast<std::size_t>(MultiByteToWideChar(CP_UTF8, 0, t.data(), int(t.size()), nullptr, 0)), L'\0');
    MultiByteToWideChar(CP_UTF8, 0, t.data(), int(t.size()), w.data(), int(w.size()));
    return w;
}
std::string lastWhy() { return "Windows error " + std::to_string(GetLastError()); }
} // namespace

bool fileExists(const std::string& path)
{
    const DWORD a = GetFileAttributesW(wide(path).c_str());
    return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
}

bool fileRead(const std::string& path, Bytes& out)
{
    const HANDLE f = CreateFileW(wide(path).c_str(), GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr, OPEN_EXISTING, 0, nullptr);
    if (f == INVALID_HANDLE_VALUE)
        return false;
    LARGE_INTEGER size{};
    bool ok = GetFileSizeEx(f, &size) != 0;
    out.resize(ok ? static_cast<std::size_t>(size.QuadPart) : 0);
    std::size_t at = 0;
    while (ok && at < out.size())
    {
        DWORD got = 0;
        ok = ReadFile(f, out.data() + at, static_cast<DWORD>(std::min<std::size_t>(out.size() - at, 1 << 26)), &got, nullptr) && got > 0;
        at += got;
    }
    CloseHandle(f);
    return ok;
}

static bool writeAndSync(const std::string& path, const u8* p, std::size_t n, std::string& why)
{
    const HANDLE f = CreateFileW(wide(path).c_str(), GENERIC_WRITE, 0, nullptr, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    bool ok = f != INVALID_HANDLE_VALUE;
    for (std::size_t at = 0; ok && at < n;)
    {
        DWORD put = 0;
        ok = WriteFile(f, p + at, static_cast<DWORD>(std::min<std::size_t>(n - at, 1 << 26)), &put, nullptr) && put > 0;
        at += put;
    }
    ok = ok && FlushFileBuffers(f);
    if (!ok)
        why = lastWhy();
    if (f != INVALID_HANDLE_VALUE)
        CloseHandle(f);
    return ok;
}

bool fileReplace(const std::string& from, const std::string& to, std::string& why)
{
    for (int i = 0; i < 20; i++) // a virus scanner may have it open for a moment
    {
        if (MoveFileExW(wide(from).c_str(), wide(to).c_str(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH))
            return true;
        why = lastWhy();
        if (GetLastError() != ERROR_SHARING_VIOLATION && GetLastError() != ERROR_ACCESS_DENIED)
            break;
        sleepMs(10);
    }
    return false;
}

void fileRemove(const std::string& path) { DeleteFileW(wide(path).c_str()); }

static bool makeFolder(const std::string& path) { return CreateDirectoryW(wide(path).c_str(), nullptr) || GetLastError() == ERROR_ALREADY_EXISTS; }

#else

bool fileExists(const std::string& path)
{
    struct stat s{};
    return stat(path.c_str(), &s) == 0 && !S_ISDIR(s.st_mode);
}

bool fileRead(const std::string& path, Bytes& out)
{
    FILE* f = std::fopen(path.c_str(), "rb");
    if (!f)
        return false;
    struct stat s{};
    bool ok = fstat(fileno(f), &s) == 0;
    out.resize(ok ? static_cast<std::size_t>(s.st_size) : 0);
    ok = ok && (out.empty() || std::fread(out.data(), 1, out.size(), f) == out.size());
    std::fclose(f);
    return ok;
}

static void syncFile(int fd)
{
#if defined(__APPLE__)
    if (fcntl(fd, F_FULLFSYNC) == 0)
        return;
#endif
    fsync(fd);
}

static bool writeAndSync(const std::string& path, const u8* p, std::size_t n, std::string& why)
{
    FILE* f = std::fopen(path.c_str(), "wb");
    bool ok = f && (n == 0 || std::fwrite(p, 1, n, f) == n) && std::fflush(f) == 0;
    if (!ok)
        why = std::strerror(errno);
    if (f)
    {
        syncFile(fileno(f));
        std::fclose(f);
    }
    return ok;
}

bool fileReplace(const std::string& from, const std::string& to, std::string& why)
{
    if (std::rename(from.c_str(), to.c_str()) != 0)
    {
        why = std::strerror(errno);
        return false;
    }
    const std::size_t cut = to.find_last_of('/');
    const int d = ::open(cut == std::string::npos ? "." : cut == 0 ? "/" : to.substr(0, cut).c_str(), O_RDONLY);
    if (d >= 0)
    {
        syncFile(d); // the name, too
        ::close(d);
    }
    return true;
}

void fileRemove(const std::string& path) { ::unlink(path.c_str()); }

static bool makeFolder(const std::string& path) { return mkdir(path.c_str(), 0777) == 0 || errno == EEXIST; }

#endif

bool makeFolderFor(const std::string& path)
{
    const std::size_t cut = path.find_last_of("/\\");
    if (cut == std::string::npos || cut == 0)
        return true;
    const std::string folder = path.substr(0, cut);
    if (folder.size() == 2 && folder[1] == ':')
        return true;
    return makeFolder(folder) || (makeFolderFor(folder) && makeFolder(folder));
}

bool fileWriteWhole(const std::string& path, const u8* data, std::size_t size, std::string& why)
{
    makeFolderFor(path);
    const std::string temp = path + ".gmsqlite-new";
    if (writeAndSync(temp, data, size, why) && fileReplace(temp, path, why))
        return true;
    fileRemove(temp);
    return false;
}

// ---------------------------------------------------------------------------------------------------------------------

StorageInfo storageInfo() { return {}; }
bool storageReady() { return true; }
void storageStart(const std::string&) {}
void storageStrict(const std::string&, bool) {}
void whenReady(std::function<void()> f) { f(); }
void whenSaved(const std::string&, std::function<void(int)> f) { f(Ok); }

} // namespace gmsqlite
#endif

// Little-endian bytes, the order GameMaker's buffers use on every platform it runs on
#pragma once

#include "sq_core.h"

namespace gmsqlite
{

template <class... T>
inline void put(Bytes& out, const T&... v)
{
    const std::size_t at = out.size(), all = (sizeof(T) + ...);
    if (out.capacity() < at + all)
        out.reserve((at + all) * 2 + 64);
    out.resize(at + all);
    u8* p = out.data() + at;
    ((std::memcpy(p, &v, sizeof(T)), p += sizeof(T)), ...);
}

// GameMaker's HTML5 runner writes letters above 65535 (emoji) into buffers as two halves of three bytes each, which is not UTF-8. This joins them; a lone
// half becomes U+FFFD, as in JavaScript's TextEncoder. `keep` holds the result when something had to change.
std::string_view joinHalves(std::string_view t, std::string& keep);
inline std::string_view webText(std::string_view t, [[maybe_unused]] std::string& keep)
{
#if defined(__EMSCRIPTEN__)
    return joinHalves(t, keep);
#else
    return t;
#endif
}

inline void putText(Bytes& out, std::string_view t)
{
    const std::size_t at = out.size();
    if (out.capacity() < at + t.size() + 1)
        out.reserve((at + t.size() + 1) * 2 + 64);
    out.resize(at + t.size() + 1);
    if (!t.empty())
        std::memcpy(out.data() + at, t.data(), t.size());
    out[at + t.size()] = 0;
}

inline void putBytes(Bytes& out, const u8* p, std::size_t n)
{
    put(out, static_cast<u32>(n));
    if (n)
        out.insert(out.end(), p, p + n);
}

// Never reads beyond the end: then everything is 0 and ok() is false
class Reader
{
public:
    Reader(const u8* p, std::size_t n) : m_p(p), m_end(p + n) {}
    bool ok() const { return m_ok; }
    std::size_t left() const { return static_cast<std::size_t>(m_end - m_p); }

    template <class T>
    T get()
    {
        T v{};
        if (left() < sizeof(T))
        {
            m_ok = false;
            m_p = m_end;
            return v;
        }
        std::memcpy(&v, m_p, sizeof(T));
        m_p += sizeof(T);
        return v;
    }
    std::string_view text()
    {
        const void* e = left() ? std::memchr(m_p, 0, left()) : nullptr;
        if (!e)
        {
            m_ok = false;
            m_p = m_end;
            return {};
        }
        const std::string_view t(reinterpret_cast<const char*>(m_p), static_cast<std::size_t>(static_cast<const u8*>(e) - m_p));
        m_p += t.size() + 1;
        return t;
    }
    void bytes(Bytes& out)
    {
        const u32 n = get<u32>();
        if (n > left())
        {
            m_ok = false;
            m_p = m_end;
            return;
        }
        out.assign(m_p, m_p + n);
        m_p += n;
    }

private:
    const u8* m_p;
    const u8* m_end;
    bool m_ok = true;
};

} // namespace gmsqlite

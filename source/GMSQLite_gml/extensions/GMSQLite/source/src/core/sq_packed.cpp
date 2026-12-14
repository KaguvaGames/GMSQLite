// Values in bytes: what the GML helpers send (parameters) and get (rows). docs/PACKED.md
#include "sq_packed.h"

#include <cmath>

namespace gmsqlite
{
std::string_view joinHalves(std::string_view t, std::string& keep)
{
    const auto at = [&t](std::size_t i) { return i < t.size() ? static_cast<unsigned char>(t[i]) : 0u; };
    // ED A0..BF xx: the halves have no other place in UTF-8
    const auto half = [&at](std::size_t i, unsigned low, unsigned high) { return at(i) == 0xED && at(i + 1) >= low && at(i + 1) <= high && (at(i + 2) & 0xC0) == 0x80; };
    std::size_t done = 0, i = t.find('\xED');
    if (i == std::string_view::npos)
        return t;
    keep.clear();
    for (; i != std::string_view::npos; i = t.find('\xED', i))
    {
        if (!half(i, 0xA0, 0xBF))
        {
            i++;
            continue;
        }
        keep.append(t, done, i - done);
        if (half(i, 0xA0, 0xAF) && half(i + 3, 0xB0, 0xBF))
        {
            const unsigned c = 0x10000 + (((at(i + 1) & 0x0F) << 6 | (at(i + 2) & 0x3F)) << 10) + ((at(i + 4) & 0x0F) << 6 | (at(i + 5) & 0x3F));
            const char u[4] = {char(0xF0 | c >> 18), char(0x80 | (c >> 12 & 0x3F)), char(0x80 | (c >> 6 & 0x3F)), char(0x80 | (c & 0x3F))};
            keep.append(u, 4);
            i += 6;
        }
        else
        {
            keep.append("\xEF\xBF\xBD");
            i += 3;
        }
        done = i;
    }
    if (done == 0 && keep.empty())
        return t;
    keep.append(t, done, std::string_view::npos);
    return keep;
}


constexpr double kSafe = 9007199254740992.0; // 2^53

int bindNumber(sqlite3_stmt* s, int index, double v)
{
    if (v >= -kSafe && v <= kSafe && v == std::floor(v) && !(v == 0 && std::signbit(v)))
        return sqlite3_bind_int64(s, index, static_cast<i64>(v));
    return sqlite3_bind_double(s, index, v);
}

void writeRow(sqlite3_stmt* s, bool int64Always, Bytes& out, std::vector<Bytes>& blobs)
{
    const int n = sqlite3_data_count(s);
    for (int i = 0; i < n; i++)
    {
        switch (sqlite3_column_type(s, i))
        {
        case SQLITE_INTEGER: {
            const i64 v = sqlite3_column_int64(s, i);
            if (!int64Always && v >= -static_cast<i64>(kSafe) && v <= static_cast<i64>(kSafe))
                put(out, u8(CellNumber), static_cast<double>(v));
            else
                put(out, u8(CellInt64), v);
            break;
        }
        case SQLITE_FLOAT: put(out, u8(CellReal), sqlite3_column_double(s, i)); break;
        case SQLITE_TEXT: {
            const char* t = reinterpret_cast<const char*>(sqlite3_column_text(s, i));
            put(out, u8(CellText));
            putText(out, t ? std::string_view(t) : std::string_view()); // GameMaker's strings end at the first 0 byte
            break;
        }
        case SQLITE_BLOB: {
            const u8* p = static_cast<const u8*>(sqlite3_column_blob(s, i));
            const int size = sqlite3_column_bytes(s, i);
            put(out, u8(CellBlob), static_cast<u32>(size), static_cast<u32>(blobs.size()));
            blobs.emplace_back(p, p + (p ? size : 0));
            break;
        }
        default: put(out, u8(CellNull)); break;
        }
    }
}

void writeOutcome(const Outcome& o, Bytes& out)
{
    const ErrorInfo& e = o.error;
    put(out, e.code, e.extended, e.position, e.line, e.column, o.changes, o.lastId, o.milliseconds);
    putText(out, e.message);
    putText(out, e.sql);
    putBytes(out, o.packed.data(), o.packed.size());
    put(out, static_cast<u32>(o.blobs.size()));
    for (const Bytes& b : o.blobs)
        putBytes(out, b.data(), b.size());
}

bool readOutcome(const u8* p, std::size_t n, Outcome& o)
{
    Reader r(p, n);
    ErrorInfo& e = o.error;
    e.code = r.get<int>();
    e.extended = r.get<int>();
    e.position = r.get<int>();
    e.line = r.get<int>();
    e.column = r.get<int>();
    o.changes = r.get<double>();
    o.lastId = r.get<double>();
    o.milliseconds = r.get<double>();
    e.message = std::string(r.text());
    e.sql = std::string(r.text());
    r.bytes(o.packed);
    const u32 count = r.get<u32>();
    for (u32 i = 0; i < count && r.ok(); i++)
    {
        o.blobs.emplace_back();
        r.bytes(o.blobs.back());
    }
    return r.ok();
}

void writeRequest(const Request& r, bool int64Always, Bytes& out)
{
    put(out, u8(int64Always));
    putText(out, r.sql);
    putBytes(out, r.params.data(), r.params.size());
    put(out, static_cast<u32>(r.blobs.size()));
    for (const Blob& b : r.blobs)
        putBytes(out, b->data(), b->size());
}

bool readRequest(const u8* p, std::size_t n, Request& out, bool& int64Always)
{
    Reader r(p, n);
    int64Always = r.get<u8>() != 0;
    out.sql = std::string(r.text());
    r.bytes(out.params);
    const u32 count = r.get<u32>();
    for (u32 i = 0; i < count && r.ok(); i++)
    {
        auto b = std::make_shared<Bytes>();
        r.bytes(*b);
        out.blobs.push_back(std::move(b));
    }
    return r.ok();
}

} // namespace gmsqlite

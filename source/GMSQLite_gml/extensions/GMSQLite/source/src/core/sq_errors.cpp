#include "sq_core.h"

#include <chrono>
#include <thread>

namespace gmsqlite
{

ErrorInfo& lastError()
{
    static ErrorInfo* e = new ErrorInfo();
    return *e;
}

void ErrorInfo::place(std::string_view text, std::size_t offset)
{
    sql = std::string(text);
    if (offset > text.size())
        return;
    position = line = column = 1;
    for (std::size_t i = 0; i < offset; i++)
    {
        if ((static_cast<u8>(text[i]) & 0xC0) == 0x80)
            continue; // inside a letter
        position++;
        column++;
        if (text[i] == '\n')
        {
            line++;
            column = 1;
        }
    }
}

const char* codeName(int code)
{
    switch (code)
    {
    case 0: return "Ok";
    case -1: return "Error";
    case -2: return "Internal";
    case -3: return "Permission";
    case -4: return "Aborted";
    case -5: return "Busy";
    case -6: return "Locked";
    case -7: return "OutOfMemory";
    case -8: return "ReadOnly";
    case -9: return "Interrupted";
    case -10: return "InputOutput";
    case -11: return "Corrupt";
    case -12: return "NotFound";
    case -13: return "Full";
    case -14: return "CannotOpen";
    case -15: return "Protocol";
    case -17: return "SchemaChanged";
    case -18: return "TooBig";
    case -19: return "Constraint";
    case -20: return "Mismatch";
    case -21: return "Misuse";
    case -25: return "OutOfRange";
    case -26: return "NotADatabase";
    case -100: return "InvalidHandle";
    case -101: return "InvalidArgument";
    case -102: return "MissingValue";
    case -103: return "NotReady";
    case -104: return "Cancelled";
    case -105: return "TimeLimit";
    case -106: return "BufferTooSmall";
    case -107: return "NewerVersion";
    case -108: return "StorageConflict";
    default: return "Unknown";
    }
}

double nowMs()
{
    using namespace std::chrono;
    return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
}

void sleepMs(int ms)
{
#if defined(__EMSCRIPTEN__)
    (void)ms;
#else
    std::this_thread::sleep_for(std::chrono::milliseconds(ms));
#endif
}

} // namespace gmsqlite

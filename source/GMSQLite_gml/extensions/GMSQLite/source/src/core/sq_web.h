// What tools/web/bridge.js does for the C++ on HTML5
#pragma once
#if defined(__EMSCRIPTEN__)

#include "sq_core.h"

extern "C"
{
    void gmsq_later(int ms);           // call gmsq_pump() then, never from inside this call
    void gmsq_store_changed(int file); // something to save: gmsq_file_take()
    void gmsq_store_start(const char* game);
    double gmsq_zone(double seconds); // what to add to UTC for the player's clock
    void gmsq_store_delete(const char* name);
    // Runs a request in a Web Worker, with this version of this file. 0 = there are no workers
    int gmsq_remote(double job, int file, double version, const void* data, unsigned size, const void* request, unsigned bytes);
    void gmsq_remote_cancel(double job);
}

namespace gmsqlite
{
void webPumpSoon(int ms = 0);
bool webRemote(u64 job, sqlite3_file* file, const Bytes& request);
} // namespace gmsqlite

#endif

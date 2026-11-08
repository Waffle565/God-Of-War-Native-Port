// kx1 memory-card check: creation via tmp+rename, page writes, .bak once per session, short file rewritten whole.
#include "memory_card.h"
#include <cassert>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <thread>
#include <vector>
using ps2x::iop::detail::MemoryCard;
static size_t fsize(const std::string &p) { std::ifstream f(p, std::ios::binary | std::ios::ate); return f ? (size_t)f.tellg() : 0; }
static std::vector<uint8_t> rd(const std::string &p) { std::ifstream f(p, std::ios::binary); return std::vector<uint8_t>((std::istreambuf_iterator<char>(f)), {}); }
int main(int, char **argv)
{
    const std::string d = argv[1], p = d + "/play.mcd";
    std::remove(p.c_str()); std::remove((p + ".bak").c_str());
    uint8_t page[528]; for (auto &b : page) b = 0x00;
    { MemoryCard c; c.insert(p); c.setAddress(5); c.write(page, 528); }
    assert(fsize(p) == MemoryCard::ImageSize); assert(fsize(p + ".tmp") == 0); assert(fsize(p + ".bak") == 0); // new card: no backup
    auto a = rd(p); assert(a[5 * 528] == 0 && a[0] == 0xFF);
    { MemoryCard c; c.insert(p); c.setAddress(7); c.write(page, 528); c.setAddress(9); c.write(page, 528);
      std::this_thread::sleep_for(std::chrono::milliseconds(500)); }
    auto b = rd(p + ".bak"); assert(b.size() == MemoryCard::ImageSize); assert(b[5 * 528] == 0 && b[7 * 528] == 0xFF); // pre-session state
    auto m = rd(p); assert(m[7 * 528] == 0 && m[9 * 528] == 0);
    { std::ofstream t(p, std::ios::binary | std::ios::trunc); t.write((const char *)a.data(), 1000); } // truncated card
    { MemoryCard c; c.insert(p); c.setAddress(11); c.write(page, 528); }
    assert(fsize(p) == MemoryCard::ImageSize); auto t = rd(p); assert(t[11 * 528] == 0 && t[5 * 528] == 0xFF);
    std::puts("MEMCARD_OK");
}

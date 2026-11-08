#!/usr/bin/env python3
# Applies the kx1 changes (fixes taken from KIexster/god-of-war-recomp) to /root/src-mlang. Each replacement must match once.
import sys
R = '/root/src-mlang/'
edits = []
def E(path, old, new):
    edits.append((path, old, new))

# 1. ps2recomp-spr-cadena-str
E('ps2xRuntime/src/lib/ps2_memory.cpp',
'''    m_ioRegisters[channelBase + 0x00u] = (chcr & 0x0000FFFFu) | (lastTagUpper << 16u);
''',
'''    // GOW-Port (kx1, from KIexster ps2recomp-spr-cadena-str): 0xFEFF keeps the configuration (mode, direction, ASP,
    // TTE/TIE) but not STR (bit 8). The CHCR store already cleared STR in what it latched (the transfer is done when the
    // store returns), but the original CHCR arrives here and set it again: a loop polling STR would never leave.
    m_ioRegisters[channelBase + 0x00u] = (chcr & 0x0000FEFFu) | (lastTagUpper << 16u);
''')

# 2. ps2recomp-pilas-sobre-reservas
E('ps2xRuntime/src/lib/ps2_runtime.cpp',
'''    constexpr uint32_t kGuestHeapHardLimit = 0x01F00000u;
''',
'''    constexpr uint32_t kGuestHeapHardLimit = 0x01F00000u;
    // GOW-Port (kx1, from KIexster ps2recomp-pilas-sobre-reservas): end of the runtime's own pools above the heap (RPC
    // packets and servers, TLS, boot mode: 0x01F00000-0x01F31000, Kernel/Syscalls/Helpers/State.h). The interrupt and
    // callback stacks grow down from the top of RAM (16 KB each, never freed) and only stopped at 0x01F00000: past ~51
    // they would overwrite those pools silently. They now stop above them; running out is an explicit error.
    constexpr uint32_t kRuntimePoolsEnd = 0x01F31000u;
''')
E('ps2xRuntime/src/lib/ps2_runtime.cpp',
'''    m_asyncCallbackStackFloor = std::min(kGuestHeapHardLimit, PS2_RAM_SIZE);
''',
'''    m_asyncCallbackStackFloor = std::min(kRuntimePoolsEnd, PS2_RAM_SIZE);
''')
E('ps2xRuntime/src/lib/ps2_runtime.cpp',
'''        m_asyncCallbackStackFloor = std::min(std::max(hardLimit, suggestedHeapBase), PS2_RAM_SIZE);
''',
'''        m_asyncCallbackStackFloor = std::min(std::max({hardLimit, suggestedHeapBase, kRuntimePoolsEnd}), PS2_RAM_SIZE);
''')

# 3. ps2recomp-spu2-envolvente
E('ps2xIOP/src/emulator/core/sound_engine.cpp',
'''        if (exponential && !increase)
            step = step * v.envelope / 0x8000;
''',
'''        // GOW-Port (kx1, from KIexster ps2recomp-spu2-envolvente): arithmetic shift as the hardware does: a negative step
        // always moves at least 1. The division truncated small steps to 0 and an exponential release / decay stopped
        // above 0 (near 0x0FFF with shift 11 or more): the released voice never fell silent nor became free.
        if (exponential && !increase)
            step = (step * v.envelope) >> 15;
''')
E('ps2xIOP/src/emulator/core/sound_engine.cpp',
'''            const int32_t core0 = (coreOut[0][side] * master[0][side]) >> 14;
            m_mixed.push_back(clamp16(((core0 + coreOut[1][side]) * master[1][side]) >> 14));
''',
'''            // GOW-Port (kx1, from KIexster ps2recomp-spu2-envolvente): 64-bit products. 24 full-scale voices sum to ~690000
            // and times the master volume (up to 0x3FFF) overflowed int32 (undefined behaviour; the wrapped sign made
            // the final saturation clip to the opposite extreme).
            const int64_t core0 = (static_cast<int64_t>(coreOut[0][side]) * master[0][side]) >> 14;
            m_mixed.push_back(clamp16(static_cast<int32_t>(
                std::clamp<int64_t>(((core0 + coreOut[1][side]) * master[1][side]) >> 14, INT32_MIN, INT32_MAX))));
''')
E('ps2xIOP/src/emulator/core/sound_engine.cpp',
'''#include <chrono>
''',
'''#include <chrono>
#include <climits>
#include <cstdint>
''')

# 4. ps2recomp-cd-stop
E('ps2xIOP/src/emulator/imports/iop_cdvd.cpp',
'''        constexpr uint32_t kCdvdCallbackSeek = 4u;
''',
'''        constexpr uint32_t kCdvdCallbackSeek = 4u;
        constexpr uint32_t kCdvdCallbackStop = 6u; // GOW-Port: SCECdFuncStop
''')
E('ps2xIOP/src/emulator/imports/iop_cdvd.cpp',
'''            case 12: // sceCdGetDiskType
''',
'''            case 15: // GOW-Port (kx1, from KIexster ps2recomp-cd-stop): sceCdStop. Without a drive there is nothing to
                     // stop: it completes at once (the callback, if any, runs like sceCdSeek's). Unhandled, the IOP thread
                     // waiting for it spun forever.
                lastError = kCdvdErrorNone;
                signalCommandComplete();
                if (callback.address != 0u)
                {
                    completionCallback = CompletionCallback{
                        callback.address,
                        callback.gp,
                        kCdvdCallbackStop,
                    };
                }
                cpu.gpr[2] = 1u;
                return true;

            case 12: // sceCdGetDiskType
''')

# 5. ps2recomp-gs-irq-pendiente
E('ps2xRuntime/src/lib/Kernel/EeScheduler.cpp',
'''    uint32_t g_gsIrqLatched = 0u;
}
''',
'''    uint32_t g_gsIrqLatched = 0u;
    // GOW-Port (kx1, from KIexster ps2recomp-gs-irq-pendiente): when the last GS interrupt was queued and whether one
    // waits for INTC 0 to be able to take it.
    std::chrono::steady_clock::time_point g_gsIrqDispatchedAt{};
    bool g_gsIrqWaitingForIntc = false;
    unsigned g_gsIrqReports = 0u;
    // A FINISH the handler has not acknowledged this long after its interrupt was queued is queued again.
    constexpr std::chrono::milliseconds kGsFinishRetry{100};
}
''')
E('ps2xRuntime/src/lib/Kernel/EeScheduler.cpp',
'''    const uint32_t rising = active & ~g_gsIrqLatched;
    g_gsIrqLatched = active;
    if (rising != 0u)
    {
        dispatchIrq(false, 0u);
    }
}
''',
'''    const uint32_t rising = active & ~g_gsIrqLatched;
    g_gsIrqLatched = active;
    if (rising != 0u)
    {
        // GOW-Port (kx1): the edge counted as handled even when it could not be delivered. With INTC cause 0 disabled
        // (the game enables and disables it) or no enabled handler at that moment, dispatchIrq queued nothing, the bit
        // stayed 1 and no new edge came: the game waited for its "GS done" flag forever. The real INTC keeps the
        // request pending until it can be delivered: the edge is only latched once there is someone to deliver it to.
        bool deliverable = (m_enabledIntcMask & 1u) != 0u;
        if (deliverable)
            deliverable = std::any_of(m_intcHandlers.begin(), m_intcHandlers.end(), [this](const auto &entry)
                                      { const EeIrqHandler &h = entry.second;
                                        return h.enabled && h.cause == 0u && h.handler != 0u && m_runtime.hasFunction(h.handler); });
        if (!deliverable)
        {
            g_gsIrqLatched = active & ~rising;
            if (!g_gsIrqWaitingForIntc && g_gsIrqReports < 20u)
            {
                ++g_gsIrqReports;
                std::fprintf(stderr, "[gow-gs-irq] GS interrupt (csr=%x) while INTC 0 cannot take it (mask=%x, handlers=%zu): "
                                     "kept pending\\n", csr, m_enabledIntcMask, m_intcHandlers.size());
            }
            g_gsIrqWaitingForIntc = true;
            return;
        }
        if (g_gsIrqWaitingForIntc && g_gsIrqReports < 20u)
        {
            ++g_gsIrqReports;
            std::fprintf(stderr, "[gow-gs-irq] the pending GS interrupt is delivered now (csr=%x)\\n", csr);
        }
        g_gsIrqWaitingForIntc = false;
        g_gsIrqDispatchedAt = std::chrono::steady_clock::now();
        dispatchIrq(false, 0u);
        return;
    }
    // GOW-Port (kx1): a FINISH still set long after its interrupt was queued means the handler did not run or did not
    // acknowledge it. The game's handler only acts on a pending FINISH and acknowledges it, so queueing it again (at
    // most every kGsFinishRetry) unblocks the game instead of leaving it waiting for the flag.
    if ((active & 0x2u) != 0u)
    {
        const auto now = std::chrono::steady_clock::now();
        if (now - g_gsIrqDispatchedAt >= kGsFinishRetry)
        {
            if (g_gsIrqReports < 20u)
            {
                ++g_gsIrqReports;
                std::fprintf(stderr, "[gow-gs-irq] CSR.FINISH still set %lld ms after its interrupt (csr=%x): queued again\\n",
                             static_cast<long long>(std::chrono::duration_cast<std::chrono::milliseconds>(now - g_gsIrqDispatchedAt).count()), csr);
            }
            g_gsIrqDispatchedAt = now;
            dispatchIrq(false, 0u);
        }
    }
}
''')

# 6. ps2recomp-mpeg-fin-programa
M = 'ps2xRuntime/src/lib/Kernel/Stubs/MPEG.cpp'
E(M,
'''            // GOW-Port: bytes aceptados por sceMpegDemuxPssRing, para saber si sceMpegCbNodata aporto datos.
            uint64_t demuxedBytes = 0u;
''',
'''            // GOW-Port: bytes aceptados por sceMpegDemuxPssRing, para saber si sceMpegCbNodata aporto datos.
            uint64_t demuxedBytes = 0u;
            // GOW-Port (kx1, from KIexster ps2recomp-mpeg-fin-programa): bytes from the program end code (0x1B9) to the
            // end of what was received; they do not count as consumed (see appendPssBytes).
            size_t bytesFromProgramEnd = 0u;
''')
E(M,
'''                if (streamId == kMpegProgramEnd)
                {
                    playback.streamEnded = true;
''',
'''                if (streamId == kMpegProgramEnd)
                {
                    playback.bytesFromProgramEnd = buffer.size();
                    playback.streamEnded = true;
''')
E(M,
'''        void appendPssBytes(uint32_t mpegAddr,
                            MpegPlaybackState &playback,
                            const uint8_t *data,
                            size_t size,
                            uint32_t guestAddr,
                            std::vector<MpegStreamCallbackEvent> &callbackEvents)
        {
            if (!data || size == 0)
            {
                return;
            }
''',
'''        // GOW-Port (kx1, from KIexster ps2recomp-mpeg-fin-programa): returns the bytes consumed. Like libmpeg's
        // sceMpegDemuxPss, demuxing stops at the program end code (0x1B9): neither it nor what follows counts as consumed,
        // and an input that starts with it returns 0. God of War reads the PSS in 0x4000-byte blocks and the last one
        // (the 0x1B9 and the rest of the block with old ring data) counted as consumed whole: its sceMpegCbNodata
        // callback (0x18AAA8) only returns when demuxing returns 0 or 0x2000 bytes of video are pending, so at the end
        // of some movies (P04MP05.PSW) it asked for data forever.
        size_t appendPssBytes(uint32_t mpegAddr,
                              MpegPlaybackState &playback,
                              const uint8_t *data,
                              size_t size,
                              uint32_t guestAddr,
                              std::vector<MpegStreamCallbackEvent> &callbackEvents)
        {
            if (!data || size == 0)
            {
                return 0u;
            }
''')
E(M,
'''                if (playback.cdStreamGeneration == g_mpeg_stub_state.cdStreamGeneration)
                {
                    playback.sawInput = true;
                    return;
                }
''',
'''                if (playback.cdStreamGeneration == g_mpeg_stub_state.cdStreamGeneration)
                {
                    playback.sawInput = true;
                    const bool startsWithProgramEnd = size >= 4u && data[0] == 0x00u && data[1] == 0x00u &&
                                                      data[2] == 0x01u && data[3] == kMpegProgramEnd;
                    return startsWithProgramEnd ? 0u : size;
                }
''')
E(M,
'''                playback.pssGuestAddrs.push_back(guestAddr + static_cast<uint32_t>(i));
            }
            processPssBuffer(mpegAddr, playback, callbackEvents);
        }
''',
'''                playback.pssGuestAddrs.push_back(guestAddr + static_cast<uint32_t>(i));
            }
            playback.bytesFromProgramEnd = 0u;
            processPssBuffer(mpegAddr, playback, callbackEvents);
            return size - std::min(size, playback.bytesFromProgramEnd);
        }
''')
E(M,
'''                appendPssBytes(
                    mpegAddr,
                    playback,
                    src,
                    chunk,
                    curAddr,
                    callbackEvents);
                copied += chunk;
            }
''',
'''                const size_t accepted = appendPssBytes(
                    mpegAddr,
                    playback,
                    src,
                    chunk,
                    curAddr,
                    callbackEvents);
                copied += accepted;
                if (accepted < chunk)
                {
                    break;
                }
            }
''')

fail = False
cache = {}
for path, old, new in edits:
    if path not in cache:
        cache[path] = open(R + path, encoding='utf-8').read()
    n = cache[path].count(old)
    if n != 1:
        print('NO MATCH (%d): %s: %s' % (n, path, old.splitlines()[0]))
        fail = True
        continue
    cache[path] = cache[path].replace(old, new)
if fail:
    sys.exit(1)
for path, text in cache.items():
    open(R + path, 'w', encoding='utf-8', newline='\n').write(text)
print('applied', len(edits), 'edits to', len(cache), 'files')

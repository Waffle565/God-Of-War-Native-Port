#!/usr/bin/env python3
# kx1: memory-card safety (after KIexster ps2recomp-memcard-segura), adapted to the Switch (fsdev rename does not replace
# an existing file; the .bak is written from a snapshot on a background thread so a save does not stall the IOP).
import sys
R = '/root/src-mlang/ps2xIOP/src/emulator/core/'
edits = []
def E(path, old, new):
    edits.append((path, old, new))

C = 'memory_card.cpp'
H = 'memory_card.h'
E(C, '''#include <algorithm>
#include <fstream>
#include <iostream>
''', '''#include <algorithm>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <memory>
#include <thread>
''')
E(C, '''        m_present = true;
        m_loaded = false;
        m_fileExists = false;
        m_image.clear();
''', '''        m_present = true;
        m_loaded = false;
        m_fileExists = false;
        m_fileComplete = false;
        m_backedUp = false;
        m_image.clear();
''')
E(C, '''        m_fileExists = true;
        file.read(reinterpret_cast<char *>(m_image.data()), static_cast<std::streamsize>(m_image.size()));
    }
''', '''        m_fileExists = true;
        file.read(reinterpret_cast<char *>(m_image.data()), static_cast<std::streamsize>(m_image.size()));
        // GOW-Port (kx1): a shorter file (interrupted copy, half-created card) is rewritten whole at the first write
        m_fileComplete = file.gcount() == static_cast<std::streamsize>(m_image.size());
        if (!m_fileComplete)
            std::cerr << "[SIO2] the memory card " << m_path << " has " << file.gcount() << " of " << m_image.size()
                      << " bytes: it is rewritten whole at the first write" << std::endl;
    }

    namespace
    {
        // GOW-Port (kx1): writes `bytes` to <target>.tmp and renames it over <target>, so an interruption never leaves a
        // truncated target. The Switch's fsdev rename fails when the target exists: it is removed first then.
        bool writeFileReplacing(const std::string &target, const uint8_t *bytes, size_t size)
        {
            const std::string temporary = target + ".tmp";
            {
                std::ofstream file(temporary, std::ios::binary | std::ios::trunc);
                if (file)
                    file.write(reinterpret_cast<const char *>(bytes), static_cast<std::streamsize>(size));
                if (file)
                    file.flush();
                if (!file)
                {
                    file.close();
                    std::remove(temporary.c_str());
                    return false;
                }
            }
            if (std::rename(temporary.c_str(), target.c_str()) == 0)
                return true;
            std::remove(target.c_str());
            if (std::rename(temporary.c_str(), target.c_str()) == 0)
                return true;
            std::remove(temporary.c_str());
            return false;
        }
    }

    void MemoryCard::backupOnce()
    {
        // GOW-Port (kx1, after KIexster ps2recomp-memcard-segura): before the first change of each session the card as it
        // was goes to <path>.bak (a save that goes wrong, or a runtime failure, does not take the previous one with it).
        // Called before m_image changes, so the image is still the file's content; written from a copy on a background
        // thread (8 MB to the SD card would stall the IOP in the middle of the save).
        if (m_backedUp || !m_fileExists || !m_fileComplete)
            return;
        m_backedUp = true;
        auto snapshot = std::make_shared<std::vector<uint8_t>>(m_image);
        const std::string backup = m_path + ".bak";
        try
        {
            std::thread([snapshot, backup] {
                if (!writeFileReplacing(backup, snapshot->data(), snapshot->size()))
                    std::cerr << "[SIO2] could not write the memory card backup " << backup << std::endl;
            }).detach();
        }
        catch (const std::exception &)
        {
            std::cerr << "[SIO2] could not start the memory card backup " << backup << std::endl;
        }
    }
''')
E(C, '''        if (!m_fileExists)
        {
            // Primera escritura: se crea el archivo con la imagen entera
            std::ofstream file(m_path, std::ios::binary | std::ios::trunc);
            if (!file)
            {
                std::cerr << "[SIO2] no se puede crear la memory card " << m_path << std::endl;
                return;
            }
            file.write(reinterpret_cast<const char *>(m_image.data()), static_cast<std::streamsize>(m_image.size()));
            m_fileExists = static_cast<bool>(file);
            std::cerr << "[SIO2] memory card creada en " << m_path << std::endl;
            return;
        }
''', '''        if (!m_fileExists || !m_fileComplete)
        {
            // First write without a complete file: the whole image goes to <path>.tmp, renamed over <path> (kx1: a
            // crash or power loss in the middle no longer leaves a truncated card)
            if (!writeFileReplacing(m_path, m_image.data(), m_image.size()))
            {
                std::cerr << "[SIO2] no se puede crear la memory card " << m_path << std::endl;
                return;
            }
            if (!m_fileExists)
                std::cerr << "[SIO2] memory card creada en " << m_path << std::endl;
            m_fileExists = true;
            m_fileComplete = true;
            return;
        }
''')
E(C, '''        const size_t count = std::min<size_t>(size, ImageSize - start);
        for (size_t i = 0; i < count; ++i)
''', '''        const size_t count = std::min<size_t>(size, ImageSize - start);
        backupOnce();
        for (size_t i = 0; i < count; ++i)
''')
E(C, '''        const size_t count = std::min<size_t>(RawPageSize * PagesPerBlock, ImageSize - start);
        std::fill_n(''', '''        const size_t count = std::min<size_t>(RawPageSize * PagesPerBlock, ImageSize - start);
        backupOnce();
        std::fill_n(''')
E(H, '''        void persist(uint32_t offset, size_t size);
''', '''        void persist(uint32_t offset, size_t size);
        void backupOnce(); // GOW-Port (kx1): <path>.bak once per session, before the first change
''')
E(H, '''        bool m_fileExists = false;
''', '''        bool m_fileExists = false;
        bool m_fileComplete = false; // GOW-Port (kx1): the file has ImageSize bytes (written page by page from then on)
        bool m_backedUp = false;     // GOW-Port (kx1): this session's <path>.bak is done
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

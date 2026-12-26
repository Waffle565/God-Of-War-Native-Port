# g1pb-card (2026-12-26): state of a GoW1 card after a PC card run (port/g1pb/cardrun.sh).
# usage: python -I port/g1pb/cardcheck.py CARD [SOURCE]
# Prints md5 (and pages changed against SOURCE), the .bak / .tmp next to CARD, whether a write recovery is pending
# (backup-2 marker pages set), ECC errors in the pages of the save directory's files, and the save slots
# (data file number, play time; the zone names are left out on purpose).
import hashlib, os, struct, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import types  # noqa: E402
_src = open(os.path.join(sys.path[0], 'mcd_slots.py')).read()
m = types.ModuleType('mcd_slots')  # the tool parses its arguments at import: take its code without the command part
exec(compile(_src[:_src.index('\nap = argparse')], 'mcd_slots.py', 'exec'), m.__dict__)


def md5(b):
    return hashlib.md5(b).hexdigest()


def report(path, source=None):
    raw = open(path, 'rb').read()
    line = f'{os.path.basename(path)}: {len(raw)} bytes md5 {md5(raw)}'
    if source:
        src = open(source, 'rb').read()
        changed = sum(raw[p * m.RAW:(p + 1) * m.RAW] != src[p * m.RAW:(p + 1) * m.RAW] for p in range(len(src) // m.RAW))
        line += f', source md5 {md5(src)}, pages changed {changed}'
    print(line)
    for ext in ('.bak', '.tmp', '.bak.tmp'):
        if os.path.exists(path + ext):
            b = open(path + ext, 'rb').read()
            same = ' = source' if source and b == open(source, 'rb').read() else ''
            print(f'  {os.path.basename(path)}{ext}: {len(b)} bytes md5 {md5(b)}{same}')
    card = m.Card(raw)
    b2, = struct.unpack_from('<I', card.page(0), 0x44)
    pending = any(card.page(b2 * 16 + i) != b'\xff' * m.PAGE for i in range(2))
    print(f'  write recovery pending (backup-2 markers set): {pending}')
    d = card.find(m.DIR)
    bad = 0
    if d:
        for name, mode, length, cl, mt in card.entries(d[0], d[1]):
            if mode & 0x8000 and mode & 0x10 and name not in ('.', '..'):
                bad += sum(not card.ecc_ok(p) for p in card.file_pages(cl, length))
    print(f'  ECC errors in the save files: {bad}')
    _, out, _ = m.slots(card)
    for k, s in enumerate(out, 1):
        print(f'  slot {k}: ' + ('empty' if s is None else f'data{s["data"]}.bin play time {s["time"]:.0f} s saved {s["mtime"]}'))


if __name__ == '__main__':
    report(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)

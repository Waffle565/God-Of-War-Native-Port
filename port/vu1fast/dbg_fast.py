"""dbg_fast.py <pc hex> <key8 hex>: the fast-variant search for one block of the micro images (debug)"""
import importlib.util, os, sys
spec = importlib.util.spec_from_file_location("vgen", os.path.join(os.path.dirname(__file__), "gen", "vu1n_gen.py"))
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
g.LOCALS = True
pc = int(sys.argv[1], 16); want = sys.argv[2]
d = os.path.join(os.path.dirname(__file__), "..", "vu1_micro")
for f in sorted(os.listdir(d)):
    code = open(os.path.join(d, f), 'rb').read()
    if len(code) != g.CODE_SIZE: continue
    pairs = g.extent(code, pc)
    if not pairs: continue
    key = g.fnv_block(pc, [w for pr in pairs for w in pr])
    if f"{key & 0xFFFFFFFF:08x}" != want: continue
    orig_run = g._search
    def search(run):
        best = orig_run(run)
        (body, nd, score, req, fails), Emap = best
        print("score", score, "Emap", sorted(Emap.items(), key=str))
        for fl in fails: print("fail culprits", sorted((o, Emap.get(o, g.FAST_E0)) for o in fl))
        return best
    g._search = search
    tgt = g.branch_target(pc, pairs)
    if tgt is not None and tgt != pc:
        pb = g.extent(code, tgt)
        kb = g.fnv_block(tgt, [w for pr in pb for w in pr])
        r = g.fast_cycle(pc, pairs, tgt, pb, "A", "B")
    else:
        g.gen_block(pc, pairs, [], "A")
        r = g.fast_self_loop(pc, pairs, "A")
    print("\n".join(l for l in r[0] if "maddc" in l))
    break

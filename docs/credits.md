# Credits: code taken from other ports

## KIexster/god-of-war-recomp
A parallel God of War port by another person (local clone `ref/other-recomp-git`). Since late October 2026 it builds
on our runtime (his `patches/ps2recomp-waffle-runtime.patch` + topic patches); several of his fixes credit
danielalves96/gow-pc-port for the idea. The user approved taking useful parts; everything taken is listed here with
his patch name. His commits are never re-used under his identity: the ports are re-written onto our tree and
committed by us.

### kx1 (2026-11-08, from his d1d11ec; `port/switch/kx1.patch` on `/root/src-mlang`, package update_dips41)
| his patch | what it fixes | our files |
|---|---|---|
| `ps2recomp-spr-cadena-str` | a scratchpad DMA chain left STR set in CHCR after it finished | ps2_memory.cpp `processScratchpadChain` |
| `ps2recomp-pilas-sobre-reservas` | interrupt / callback stacks could grow into the runtime's RPC / TLS / boot pools | ps2_runtime.cpp (stack floor 0x01F31000) |
| `ps2recomp-spu2-envolvente` | exponential release / decay stopped above 0 (voices never freed); int32 overflow in the master mix | sound_engine.cpp |
| `ps2recomp-cd-stop` | sceCdStop unhandled: the IOP thread waiting for it spun forever | iop_cdvd.cpp (case 15) |
| `ps2recomp-gs-irq-pendiente` | a GS interrupt raised while INTC 0 could not take it was lost; an unacknowledged FINISH is re-queued after 100 ms | EeScheduler.cpp `pollGsInterrupt` |
| `ps2recomp-mpeg-fin-programa` | the PSS block holding the program end code counted as consumed whole, so some movies asked for data forever at their end | MPEG.cpp `appendPssBytes` |
| `ps2recomp-memcard-segura` (adapted) | the card file created through a temporary + rename, a short file rewritten whole, `<card>.bak` once per session | memory_card.cpp/.h (docs/saves.md) |

Reviewed and not taken (our tree already has it or an equivalent, or it does not apply to the Switch build): see
docs/performance.md "Fixes and optimizations from KIexster's port (kx1)".

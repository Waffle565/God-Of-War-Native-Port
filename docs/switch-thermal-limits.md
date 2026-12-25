# Switch thermal limits (fan, sleep, shutdown, battery charging)

Desk research 2026-12-25, no console run. What the Switch firmware itself does as it heats up, so a test stop
ceiling can be chosen against the real limits rather than guessed. Erista (original, "Icosa") unless marked;
Mariko = "IcosaMariko" (V2), Lite = "Hoag", OLED = "Aula". Every number below comes from the source in its row.

## The fair console is not stock (user, 2026-12-25)
The user's Switch (the fair console, the one all our temperature runs use) is **delidded and uses PTM (phase-change
material) instead of thermal paste**. So every measurement in GoW II docs/performance.md and GoW1 docs/fair-readiness.md
applies to this console only, not to a stock Switch, and every estimate below that uses stock values (the tskin
formula and coefficients, the SoC / board offsets, the derived table) is **indicative only**; our own measurements
count. PTM phase change: Honeywell lists **45 C** for PTM7950 (pad and paste) and the same for PTM7900
(https://advancedmaterials.honeywell.com/cn/en/products/semiconductor-materials/thermal-management/phase-change-materials/ptm7950,
https://advancedmaterials.honeywell.com/content/dam/advancedmaterials/en/documents/document-lists/electronic-materials/technical/PTM7900-ThermalManagement-Datasheet.pdf);
a reseller quotes ~30-40 psi and at least 30 min at 60 C to reach the thinnest bond line
(https://caplinq.com/ptm7950-most-thermally-conductive-phase-change-pad-with-very-low-thermal-impedance-that-works-in-vertical-applications-ptm7950.html),
and an independent test found only a partial phase change for PTM7950
(https://www.igorslab.de/en/mythos-phase-change-and-burn-in-example-measurement-with-the-honeywell-ptm7950/).
Which PTM product is in the console: not known. If a run shows the SoC temperature dropping at equal load (the SoC -
board gap shrinking after the first heat past ~45-60 C), that is the settling; GoW II docs/performance.md notes it.

## How the firmware decides (short)
- Two sensors in one TI TMP451 on I2C (addr 0x4C): **local = PCB/board** (register 0x00), **remote = SoC** (register
  0x01). Source: hekate `bdk/thermal/tmp451.h` (https://github.com/CTCaer/hekate/blob/master/bdk/thermal/tmp451.h).
  In `ts`, Location 0 = Internal (DeviceCode 0x41000001), 1 = External (0x41000002)
  (https://switchbrew.org/wiki/PTM_services#Location). This is what our `GOW_PWR_LOG` meter reads as `soc` / `pcb`
  (GoW II docs/performance.md, "GOW_PWR_LOG=1").
- The `tc` sysmodule computes a **skin temperature tskin** from SoC and PCB (IIR filter, then a linear map per mode,
  then the higher of the two). The **fan** follows tskin through a rate table; **sleep** is triggered from tskin
  timers or from raw SoC / PCB. Formula and sleep rules: CTCaer's explanation quoted in Status Monitor Overlay
  docs (https://github.com/masagrator/Status-Monitor-Overlay/blob/master/docs/modes.md#additional-info).
  Linear map, when the filtered value is >= 38000 mC: `tskin = (coef0 * T + 1000 * coef1) / 10000 + 500` (mC).
- Battery: the fuel gauge temperature selects a charge rule (lower charge voltage when hot); see the battery table.

## Values

### Sleep / shutdown
| Value | Sensor | Mode | Meaning | Source |
|---|---|---|---|---|
| >= 84 C | SoC (raw) | both | immediate sleep | Status Monitor modes.md (CTCaer) |
| >= 84 C | PCB (raw) | both | immediate sleep | same |
| >= 63 C | tskin | docked ("Console") | immediate sleep; < 63 clears the timers | same |
| 58 C <= tskin < 61 C | tskin | handheld | 60 s timer, sleep if still hot when it ends | same |
| 61 C <= tskin < 63 C | tskin | handheld | 10 s timer, sleep if still hot | same |
| >= 63 C | tskin | handheld | immediate sleep; < 58 clears both timers | same |
| 96000 mC (Erista), 98750 mC (Mariko) | SoC (TMP451 remote) | both | `ts` `remote_shutdown_temperature_high_limit_milli_c` (5.0.0+, PlatformConfig) | https://switchbrew.org/wiki/System_Settings#ts |
| 0 mC (Erista), -12500 mC (Mariko) | SoC offset | both | `ts` `remote_temperature_offset_milli_c` (hekate also writes -12.5 C on Mariko, 0 on Erista: `bdk/thermal/tmp451.c` `tmp451_init`) | same; https://github.com/CTCaer/hekate/blob/master/bdk/thermal/tmp451.c |
| 47500 mC (not Aula), 45500 (Aula) | tskin | handheld | `tc` `holdable_tskin` (11.0.0+); above it the fan goes to 100 % (Switch-OC-Suite note) | System_Settings#tc; https://github.com/hanai3Bi/Switch-OC-Suite/blob/master/system_settings.md |
| 60000 mC (not Aula), 50000 (Aula) | tskin | docked | `tc` `touchable_tskin` (11.0.0+); above it fan 100 % (same note) | same |
| 28800000 ms (8 h) | tskin | - | `tc.low-temperature-burn` `time_span`, `detection_enabled` = true (11.0.0+); before: `tcap` `continuous_high_skin_temperature_milli_seconds`. The temperature it uses: not found | System_Settings |

### Fan (`tc` rate tables, values in mC of tskin and rate 0-255)
Entries are `[tskin from, tskin to, rate from, rate to]` (column meaning inferred from the values, the page does not
label them; 255 = full). Source: https://switchbrew.org/wiki/System_Settings#tc (12.0.0+ these live in the
PlatformConfig titles).
- `tskin_rate_table_handheld` (1.0.0+): `[[-1000000, 40000, 0, 0], [36000, 43000, 51, 51], [43000, 48000, 51, 102],
  [48000, 53000, 102, 153], [53000, 1000000, 153, 153], [48000, 1000000, 153, 153]]`
  -> off until tskin 40 C (back off below 36 C), 20 % to 43 C, ramp to 40 % at 48 C, 60 % at 53 C and above.
- `tskin_rate_table_console` (5.0.0+, all models but Aula): `[[-1000000, 40000, 0, 0], [36000, 43000, 51, 51],
  [43000, 53000, 51, 153], [53000, 58000, 153, 255], [58000, 1000000, 255, 255]]` -> 100 % at tskin 58 C.
  (1.0.0-4.1.0 had no fan-off row.)
- Coefficients (`tskin_soc_coefficients_*`, `tskin_pcb_coefficients_*`, 6.0.0+): Erista/Copper handheld SoC
  `[5464, 174190]`, PCB `[5817, 129580]`; console SoC `[6182, 112480]`, PCB `[6396, 119440]`. Mariko handheld SoC
  `[5675, 203453]`, PCB `[6357, 168124]`; Mariko console SoC `[6728, 129810]`, PCB `[7338, 112161]`.
  `iir_filter_gain_soc` / `_pcb` = 100, `tskin_select` / `rate_select` = "both", `sleep_enabled` = true.

**Derived (my arithmetic from the formula and the Erista coefficients above, steady state, not measured):** the raw
temperature at which one sensor alone reaches a tskin step.
| tskin | 40 (fan on) | 43 | 48 | 53 | 58 (HH 60 s timer / DK fan 100 %) | 61 | 63 (sleep) |
|---|---|---|---|---|---|---|---|
| handheld SoC | 40.4 | 45.9 | 55.1 | 64.2 | 73.4 | 78.8 | 82.5 |
| handheld PCB | 45.6 | 50.8 | 59.4 | 68.0 | 76.6 | 81.7 | 85.2 (84 raw rule first) |
| docked SoC | 45.7 | 50.6 | 58.6 | 66.7 | 74.8 | 79.7 | 82.9 |
| docked PCB | 43.1 | 47.8 | 55.6 | 63.4 | 71.2 | 75.9 | 79.0 |
Our 15-min GoW II heat test (handheld, fair-readiness.md s. 4) ended at SoC 45.6 / PCB 46.6 C: tskin ~= 42.8 C,
inside the 20 % fan band, ~15 C of tskin below the first handheld sleep timer.

### Battery (charging rules, Atmosphère `powctl`, reimplementation of Nintendo's)
`ChargeParameters {temp_min, temp_low, temp_high, temp_max}` in C; level = TooLow below min, Low below low, Medium
below high, High below max, TooHigh above
(https://github.com/Atmosphere-NX/Atmosphere/blob/master/libraries/libstratosphere/source/powctl/driver/impl/powctl_charger_parameters.board.nintendo_nx.inc,
level logic in `stratosphere/boot/source/boot_check_battery.cpp`).
| Battery version (cal) | min | low | high | max | Source |
|---|---|---|---|---|---|
| 0 (also Aula v0) | 4 | 17 | 51 | 60 | `ChargeParametersForBatteryVersion0` |
| 1 | 1 | 19 | 48 | 59 | `ChargeParametersForBatteryVersion1` |
| 2 | 1 | 19 | 48 | 59 | `ChargeParametersForBatteryVersion2` |
- Version 0 rules: Medium charge voltage limit 4208 mV, fast-charge current up to 2048 mA; High drops the limit to
  3952 mV (below 4050 mV cell voltage); TooHigh rules have `reinitialize_charger` false and limit 3952 / 4208 mV.
  Whether TooHigh stops charging outright: not determined from this code. These rules are used by the `boot`
  sysmodule; that `psm` uses the same table at run time is likely (same `powctl` library) but not verified.
- Which battery version our console has (PRODINFO `BatteryVersion`): not known.
- Nintendo: charge where the ambient temperature is 5-35 C (https://nintendo.com/ph/support/switch/power/warning.html).
- `bgtc` `high_temperature_stop_seconds` = 300 (21.0.0+), meaning not documented (System_Settings#bgtc).

### Not the firmware: hekate's own fan curve (only while hekate/Nyx runs)
SoC >= 42 C duty 51, >= 47 -> 76, >= 52 -> 102 (of 236), <= 39 off: `fan_set_from_temp` in
https://github.com/CTCaer/hekate/blob/master/bdk/thermal/fan.c, called from Nyx `gui.c`. Not relevant in a game.

## Not found
- **Temperature-driven clock throttling in HOS:** no documented threshold. `apm` has `GetThrottlingState`
  (CPU / GPU throttle ratios, https://switchbrew.org/wiki/PTM_services#ThrottlingState) and settings
  `throttling_for_undock_enabled` / `throttling_for_smpd_enabled` (System_Settings#apm), but nothing ties them to a
  temperature. As far as these sources go, the firmware fans up and then sleeps; it does not lower clocks for heat.
- Battery temperature at which the system sleeps or shuts down: not found (only the charge-rule levels above).
- PCB / SoC hardware THERM / ALERT limits set in the TMP451 by HOS (ts `SetAlertThreshold` / `SetThermThreshold`
  exist on 17.0.0+, values not documented); hekate disables the ALERT pin.
- A Nintendo or teardown source with numbers for any of the above.

## Conflicts / caveats
- The sleep rules (84 / 63 / 61 / 58 C) come from one source (CTCaer via Status Monitor docs), not from switchbrew.
- In the quoted formula the console PCB branch multiplies `soc_adj`, not `pcb_adj` (as printed); the derived docked
  PCB row assumes `pcb_adj`.
- `holdable_tskin` 47.5 C is below the handheld fan table's top row (53 C): if the Switch-OC-Suite reading is right,
  handheld fan reaches 100 % at tskin 47.5 C, which the rate table alone would not show.

## For a stop ceiling
The project's 48 C board rule (fair-readiness.md) is a caution of our own, far from the firmware's: the first
handheld action is the 60 s sleep timer at tskin 58 C (~SoC 73 C or PCB 77 C alone) and the hard limit is 84 C raw.
A ceiling of tskin < 53 C (handheld SoC <= ~64 C, PCB <= ~68 C) keeps the console out of every sleep path with
margin; docked the sleep is at tskin 63 C. Battery: stay below the "high" level (51 C v0 / 48 C v1-2), where
charging is cut back.

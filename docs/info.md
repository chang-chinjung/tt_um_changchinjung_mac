<!---
This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.
-->

## How it works

This project integrates a **2×2 INT8 charge-domain analog MAC accelerator** with a **30 MHz N=3 All-Digital PLL (ADPLL)** inside a single **Tiny Tapeout GF180 1×1 tile** (`346.64 × 160.72 µm`) using **zero external analog pins** (`analog_pins: 0`, `uses_vapwr: false`, strictly `Metal1–Metal4` user layout with zero `Metal5`/`Via4`/`FuseTop`, official `VDPWR`/`VGND` power interface).

### Architecture (Scheme B 1×1 rev3b — M1–M4 Only, GDS SHA256 `c489c57d1d99de4506954e2ea0b934b0bfcaabaf14217a99a4246c23fed6b164`)
1. **On-Chip Ratiometric Reference (`ref_gen_c`)**: Generates `VRH` (`0.8·VDD`), `VCM` (`0.5·VDD`), and `VRL` (`0.2·VDD`) internally using a 120 kΩ ratiometric ladder and three Miller-compensated op-amp buffers built with GF180 PDK MOSCAPs (`cap_nmos_03v3_b`, phase margin `46°–81°` across TT/SS/FF).
2. **Shared 8-Bit R-2R DAC + Sample-and-Hold (`xr2r_c` + `sh_vctrl`)**: A single 8-bit 10 kΩ/20 kΩ R-2R DAC serves both the ADPLL `vctrl` loop (continuous tracking) and MAC/calibration voltage generation (300–500 ns S&H hold windows). Hardware delay cells (`3× dlyb_1 + 1× dlyc_1`) enforce `> 450 ps` make-before-break and `> 2.9 ns` break-before-switch margins with zero `sh_en` handover glitch across TT/SS/FF and ±20% OCV skew.
3. **256-Unit Finger-MOM Capacitive Array + Switch Matrix + Hold Cap + StrongARM Comparator (`mom_array` + `array_sw` + `caphold` + `xcmp`)**:
   - `mom_array` (`330.2 fF` total Magic PEX, M1–M3 caged fingers + M4 top plate, bank matching `0.000%–0.063%`) and `caphold` (`194.2 fF` M1–M4 checkerboard MOM) form signed two-term charge-domain MAC accumulation followed by 8-bit SAR digitization (`xcmp`).
   - Standalone SPICE 20-row verification achieves `15/15` non-saturated rows within `±1 LSB` (`max |err| = 1 LSB`; full-rail saturation error `−4..+7 LSB` disclosed).
4. **30 MHz N=3 ADPLL (`dco_core` + `tdc_core` + `adpll_digital`)**:
   - `dco_core` (9-stage current-starved ring oscillator with nine `cap_nmos_03v3_b` stage loads) and `tdc_core` (8-tap starved delay line with MOSCAP loads and 90 kΩ bias resistors) provide the feedback clock and phase measurements. The extracted DCO reaches `29.70–30.04 MHz` around the target codes `TT c54 / SS c83 / FF c25`. Pre-silicon co-simulation at 5 MHz SCK reaches lock in `2.34–4.44 µs` across TT/SS/FF.

## How to test

1. Apply a **10 MHz** reference clock on `clk`, assert `ena = 1`, and release `rst_n` (`0 -> 1`).
2. Communicate over **SPI Mode 0** (`ui_in[0] = SCK`, `ui_in[1] = MOSI`, `ui_in[2] = CS_n`, `uo_out[0] = MISO`) at the verified primary operating frequency of **5 MHz SCK** (also stress-tested up to 10 MHz):
   - Write `0x00 <- 0x04` (`ADPLL_EN = 1`). Poll status register `0x01` until `PLL_LOCK` (bit 0) is set. `BUSY` is bit 3.
   - For each calibration point (DAC code 128 or 192, with 160 as an optional check), write the code to `0x0A` and write `0x00 <- 0x06`. Poll for `CONV_DONE` (bit 1), check `0x0C` for errors, and read the raw code from `0x08`.
   - For a 2×2 MAC, write activations to `0x06/0x07`, issue `0x00 <- 0x05`, and stream weights in order to `0x02..0x05`. Use a 2 µs pause after the `0x03` frame for the first row conversion, as exercised in co-simulation. Poll for `MAC_DONE` (bit 2) or an error (bit 4). On success, read both raw results from `0x08/0x09` and apply host calibration. If `0x0C` returns `5` (`ERR_PLL_LOSS`), the previous results remain available. Wait for lock and resend the vector.

## External hardware

No external analog hardware or pins required; only a standard digital SPI host (5 MHz primary) and 10 MHz `clk` source.

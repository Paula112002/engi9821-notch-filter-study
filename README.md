# Comparative Notch Filter Study — ENGI 9821

**Paula Ebubechukwu Uwe | 202583591 | Memorial University | Winter 2026**

## Overview

This project removes a 1 kHz sinusoidal interference from a speech recording using five digital filter architectures, then benchmarks them on SNR improvement, transition bandwidth, group delay, and computational cost.

| Filter | Type | Order | Design Method |
|---|---|---|---|
| IIR Notch | 2nd-order pole-zero | 2 | Manual placement (r = 0.95) |
| Butterworth | IIR bandstop | 8 | `buttord` → bilinear transform |
| Chebyshev Type I | IIR bandstop | 5 | `cheb1ord` → bilinear transform |
| Elliptic | IIR bandstop | 4 | `ellipord` → bilinear transform |
| FIR Parks–McClellan | FIR bandstop | 100 | `firpm` (constrained from est. 426) |

## Results

| Filter | Order | SNR\_out (dB) | ΔSNR (dB) |
|---|---|---|---|
| IIR Notch | 2 | 14.12 | +33.44 |
| Butterworth | 8 | 13.14 | +32.46 |
| Chebyshev I | 5 | 13.01 | +32.33 |
| Elliptic | 4 | 10.99 | +30.32 |
| FIR PM | 100 | 0.15 | +19.47 |

Input SNR: −19.32 dB

## Quick Start

1. Clone the repository
2. Place `my_voice.wav` in the root directory (alongside `simplifieddsp.m`)
3. Open MATLAB and run:
   ```matlab
   simplifieddsp
   ```
4. The script generates 7 figures and prints the SNR comparison table to the Command Window.

## Repository Structure

```
.
├── simplifieddsp.m          ← Main script (all 5 filters, SNR table, 7 figures)
├── my_voice.wav             ← Speech recording (fs = 8 kHz)
├── figures/                 ← Pre-generated output plots
│   ├── fig1_magnitude_fullband.png
│   ├── fig2_magnitude_zoomed.png
│   ├── fig3_phase_response.png
│   ├── fig4_group_delay.png
│   ├── fig5_pole_zero.png
│   ├── fig6_spectrograms.png
│   └── fig7_time_domain.png
├── .gitignore
└── README.md
```

## Requirements

- MATLAB R2020b or later (tested on R2025b)
- Signal Processing Toolbox

## License

This project was completed as coursework for ENGI 9821 — Design of Digital Signal Processing Systems at Memorial University of Newfoundland.

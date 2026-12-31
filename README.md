# xhess — Monochrome Chess

Minimalist black-and-white chess game with crisp Neo-Staunton SVG pieces, smooth 60fps animations, dual elapsed timers, full chess rules, a built-in GM+ engine (`Max` mode), and a 100% offline Android APK.

## Links
- **Play online:** https://sykoshivanshu.github.io/xhess/
- **Download Android APK:** [MonochromeChess.apk (v1.0.0)](https://github.com/sykoshivanshu/xhess/releases/latest/download/MonochromeChess.apk)

## Download & Install via Termux
```bash
termux-setup-storage
curl -L -o ~/storage/downloads/MonochromeChess.apk \
  "https://github.com/sykoshivanshu/xhess/releases/latest/download/MonochromeChess.apk"
termux-open ~/storage/downloads/MonochromeChess.apk
```

## Features
- **Strict monochrome UI** with automatic Light & Dark mode support and board-contrast toggle
- **Custom vector Neo-Staunton pieces** sharp on both light and dark squares
- **Smooth interactions**: unified mouse/touch drag-and-drop and click-to-move, legal dots/capture rings, last-move highlight, check pulse, and synthesized Web Audio sound effects
- **Complete chess rules**: castling, en passant (with pinned-pawn check), promotion (`Q/R/B/N`), SAN move history scrubbing, undo, hint arrow, flip, checkmate, stalemate, insufficient material, threefold repetition, and 50-move rule
- **Game modes**: 2 Players (pass-and-play) or vs Bot (`Easy`, `Med`, `Hard`, and `Max · GM+` featuring a 262k-entry transposition table, Zobrist hashing, PVS, null-move pruning, LMR, tapered PeSTO evaluation, opening book, and live eval bar)
- **Dual elapsed timers** for White and Black with mobile-responsive stacked layout

## Build Android APK Locally
Requires Java 11+ and Android SDK (`platforms/android-35`, `build-tools/35.0.0`):
```bash
cd android
chmod +x build.sh
./build.sh
```
The signed APK will be generated at `android/build/MonochromeChess.apk`.

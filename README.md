# DIGGORY-Cheat
Technical analysis, level/sprite viewer in **QBasic**, and in-memory trainer/patch in **Turbo Pascal** for **DIGGORY.COM** (Jim Scarlett, 1990).

> **Note:** This repository does **not** include the original `DIGGORY.COM` and `DIGGORY.DTA` files. You must have your own copy of the game to use the viewer and the patch.

Released in 1990 for MS-DOS by developer Jim Scarlett, Diggory is a prime example of late-era CGA gaming. Stripped down to the classic four-color palette and PC speaker sound effects, this arcade-puzzle hybrid proves that tight mechanics and brutal difficulty can outshine flashy graphics.

At its core, Diggory feels like a tense cross between Dig Dug and Boulder Dash. You control a small, mole-like creature tunneling through dirt to collect magic mushrooms and reach the exit gate. However, the game immediately throws multiple layers of stress at the player:
• The Egg Threat: Insect eggs spawn across the stage. If you don't eat them in time, they hatch into relentless "doombugs" that hunt you down through your own tunnels.
• Resource Management: You aren't just dodging enemies—you are fighting a constantly depleting air supply. Every move counts, turning simple navigation into a frantic race against the clock.
• Shifting Rules: To keep players on their toes, the rules for opening the exit gate subtly change between odd and even levels, forcing you to adapt your strategy on the fly.

This game proves to be too hard for me, so I took my Turbo Debugger and created a small cheat program, that allows me to finish it!

## In-Memory Patch (`CHEAT.PAS`)

The loader verifies that `DIGGORY.COM` is exactly **4334 bytes** in size, loads it as a child process without executing it (`INT 21h / 4B01h`), applies modifications directly to the RAM relative to `ChildPSP:0000h` (which corresponds to the offsets in the disassembled code, including the PSP), and then starts the game from `ES:0100h`.

| Offset (PSP + file) | Original Bytes | Original Instruction | Patched Bytes | Effect |
| :--- | :---: | :--- | :--- | :--- |
| `$09A9`–`$09AA` | `75 04` | `JNZ 09AFh` | `EB 04` (`JMP 09AFh`) | Bypasses lethal collisions between enemies and the player's cell (`'d'`). |
| `$0AA5`–`$0AA6` | `FE 0C` | `DEC BYTE [SI]` | `90 90` (`NOP NOP`) | Prevents the air counter/timer (`0AFFh`–`0B01h`) from decrementing. |
| `$0855`–`$0856` | `88 05` | `MOV [DI], AL` | `90 90` (`NOP NOP`) | Prevents enemies from overwriting/consuming mushrooms and items on the map. |

---

## Structure of `DIGGORY.DTA` (8488 bytes)

Upon startup (`0C31h`), the game loads the entire `DIGGORY.DTA` file into memory, starting at address `301Dh`. ### Sprites (64 bytes each — 16×16 2-bit CGA pixels)
Each row occupies 4 bytes (4 pixels at 2 bits per pixel), for a total of 16 rows.

| File Offset | Content |
| :--- | :--- |
| `0x0200` | Diggory (8 frames) |
| `0x0400` | Enemies / moving creatures (8 frames) |
| `0x0600` | Doombug / secondary hazards (8 frames) |
| `0x0800` | Mushrooms / collectable items |
| `0x0840` | Wall (`'w'`) |
| `0x0880` | Gem / crystal (`'c'`) |
| `0x08C0` | Key (`'k'`) |
| `0x0900` | Tunnel / empty space (`' '`) |
| `0x0940` | Exit / goal (`'g'`) |

### Levels
- **Start offset:** `0x0B80` (`2944` decimal; `2945` using 1-based indexing in QBasic's `SEEK`).
- **Size:** `264` bytes per level (`12` rows × `22` bytes).
- **Viewer (`DIGVIEW.BAS`):** Reads the original sprites and levels directly from `DIGGORY.DTA`, remapping the 4 CGA colors (`0–3`) to a 16-color EGA palette in `SCREEN 7` (`320×200`) using double buffering (`PCOPY 1, 0`).

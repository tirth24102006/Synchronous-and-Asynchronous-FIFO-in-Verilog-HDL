# Synchronous-and-Asynchronous-FIFO-in-Verilog-HDL
verilog, verilog-hdl, fifo, synchronous-fifo, asynchronous-fifo, clock-domain-crossing, cdc, gray-code, synchronizer, rtl-design, digital-design, fpga, vivado, vlsi, hdl, testbench, icarus-verilog, dual-port-memory

# Synchronous and Asynchronous FIFO in Verilog HDL

A FIFO (First In, First Out) buffer is the standard way to pass data between a producer and a consumer that run at different speeds. This repository contains two FIFO designs written in Verilog HDL, each with its own testbench:

1. **Synchronous FIFO**: one clock for both read and write. Parameterized data width and depth.
2. **Asynchronous FIFO**: separate, unrelated write and read clocks. Uses Gray-coded pointers and two-flip-flop synchronizers to cross the clock domains safely.

Both designs are written for synthesis (no delays or simulation-only constructs in the RTL). The testbenches run with Icarus Verilog.

--- 

## Contents

- [Files in this repository](#files-in-this-repository)
- [Synchronous FIFO](#synchronous-fifo)
- [Asynchronous FIFO](#asynchronous-fifo)
- [Synchronous vs asynchronous FIFO](#synchronous-vs-asynchronous-fifo)
- [Testbenches](#testbenches)
- [How to run](#how-to-run)
- [Design notes](#design-notes)
- [Known limitations](#known-limitations)
- [Future work](#future-work)
- [Author](#author)

---

## Files in this repository

All files are in one folder, so no folder structure is needed.

| File | Design | What it is |
| --- | --- | --- |
| `syn_fifo.v` | Synchronous | Synchronous FIFO (module `syn_FIFO`), parameterized data width and depth |
| `tb_syn_FIFO.v` | Synchronous | Testbench for the synchronous FIFO |
| `asy_top_fifo.v` | Asynchronous | Top module: connects all the modules below |
| `wptr_full.v` | Asynchronous | Write pointer, Gray pointer and full flag (write clock) |
| `rptr_empty.v` | Asynchronous | Read pointer, Gray pointer and empty flag (read clock) |
| `asy_mem.v` | Asynchronous | Dual-port memory, 8 words x 8 bits |
| `2_flipflop_synchronizer.v` | Asynchronous | 2-flip-flop synchronizer, 4 bits wide (module `flipflop_synchronizer`) |
| `tb_asy_fifo.v` | Asynchronous | Testbench with two unrelated clocks |

---

## Synchronous FIFO

File: `syn_fifo.v` (module `syn_FIFO`)

### How it works

- Data is stored in a memory array of `depth` words. A **write pointer** and a **read pointer** each point at the next location to use, and both wrap around at the end of the memory.
- Each pointer is **one bit wider** than the memory address. The extra bit flips every time the pointer wraps. This is how the design tells *full* from *empty*, because both happen when the address bits of the two pointers are equal:
  - **empty**: all pointer bits are equal
  - **full**: address bits are equal, but the extra (wrap) bit is different
- A write is accepted only when the FIFO is not full, and a read only when it is not empty. A write while full, or a read while empty, is ignored.
- If a read and a write arrive in the same cycle (and the FIFO is neither full nor empty), both happen and the number of stored items stays the same. When the FIFO is full only the read happens, and when it is empty only the write happens.
- `data_out` is registered: the data appears on the clock edge after `read_en` is accepted.

### Parameters

| Parameter | Default | Meaning |
| --- | --- | --- |
| `depth` | 8 | Number of words. Must be a power of 2 and at least 2. |
| `width` | 8 | Bits per word. |

### Ports

| Port | Direction | Width | Description |
| --- | --- | --- | --- |
| `clk` | input | 1 | Clock for both read and write |
| `rst` | input | 1 | Synchronous reset, active high. Clears both pointers and `data_out` |
| `write_en` | input | 1 | Write request |
| `read_en` | input | 1 | Read request |
| `data` | input | `width` | Data to write |
| `data_out` | output | `width` | Data read from the FIFO |
| `mem_full` | output | 1 | FIFO is full |
| `mem_empty` | output | 1 | FIFO is empty |

Note the port order in the module header: `(data_out, mem_full, mem_empty, read_en, write_en, data, rst, clk)`.

---

## Asynchronous FIFO

Top module: `asy_top_fifo.v` (module `asy_top_fifo`)

### Why it is harder

The write side runs on `wclk` and the read side on `rclk`, and the two clocks have no fixed relationship. The write side needs the read pointer to decide *full*, and the read side needs the write pointer to decide *empty*, so each pointer has to cross into the other clock domain. Two problems appear when a signal crosses clock domains:

| Problem | What goes wrong | How this design handles it |
| --- | --- | --- |
| **Metastability** | A flip-flop that samples a signal changing at its clock edge can output an undefined value for a short time | Each pointer passes through **two flip-flops in series** on the receiving clock (`flipflop_synchronizer`) |
| **Multi-bit skew** | If several bits change at once (binary 3 to 4 is `011` to `100`), the receiver can sample a mix of old and new bits and get a wrong pointer | Pointers are converted to **Gray code**, where only one bit changes per step, so the receiver sees either the old value or the new one |

The delay added by the synchronizers is harmless: it only makes the flags slightly pessimistic (`mem_full` or `mem_empty` can stay high a few cycles longer than strictly needed), and it never allows an overflow or underflow.

### Architecture

```text
 wclk domain                                              rclk domain
 +-------------+  wptr_gray   +------------------+  wptr_syn   +-------------+
 |             | -----------> | f2: 2 FFs (rclk) | ----------> |             |
 | wptr_full   |              +------------------+             | rptr_empty  |
 | (mem_full)  |  rptr_syn    +------------------+  rptr_gray  | (mem_empty) |
 |             | <----------- | f1: 2 FFs (wclk) | <---------- |             |
 +------+------+              +------------------+             +------+------+
        | w_address (binary)                                          | r_address (binary)
        v                                                             v
 +-----------------------------------------------------------------------------+
 |  asy_mem: 8 x 8 memory, written on wclk, read combinationally at r_address  |
 +-----------------------------------------------------------------------------+
```

### Modules

| Module | Clock | Job |
| --- | --- | --- |
| `wptr_full` | `wclk` | Keeps the binary write pointer (memory address) and its Gray-coded copy (sent to the read side). Makes `mem_full` by comparing with the synchronized read pointer. |
| `rptr_empty` | `rclk` | Keeps the binary read pointer and its Gray copy. Makes `mem_empty` by comparing with the synchronized write pointer. |
| `flipflop_synchronizer` | receiving clock | Two flip-flops in series. Used twice: `f1` brings the read pointer into `wclk`, `f2` brings the write pointer into `rclk`. |
| `asy_mem` | `wclk` (write) | Dual-port memory. Write is synchronous; read is combinational. |
| `asy_top_fifo` | n/a | Connects all of the above and gates the memory write with `w_en & ~mem_full`. |

### Full and empty conditions

Pointers are 4 bits (3 address bits plus a wrap bit), in Gray code:

- **empty** (read side): the read Gray pointer equals the synchronized write Gray pointer.
- **full** (write side): the write Gray pointer equals the synchronized read Gray pointer with its **top two bits inverted** and the lower bits unchanged.

Both flags are registered, and each is computed from the *next* pointer value, so a flag changes on the same clock edge as the pointer that causes it.

### Ports of `asy_top_fifo`

| Port | Direction | Width | Clock | Description |
| --- | --- | --- | --- | --- |
| `wclk` | input | 1 | | Write clock |
| `wrst` | input | 1 | `wclk` | Write-side reset, active high (synchronous) |
| `w_en` | input | 1 | `wclk` | Write request |
| `data_in` | input | 8 | `wclk` | Data to write |
| `mem_full` | output | 1 | `wclk` | FIFO is full |
| `rclk` | input | 1 | | Read clock |
| `rrst` | input | 1 | `rclk` | Read-side reset, active high (synchronous) |
| `r_en` | input | 1 | `rclk` | Read request |
| `data_out` | output | 8 | `rclk` | Data at the current read address |
| `mem_empty` | output | 1 | `rclk` | FIFO is empty |

### Behaviour to be aware of

- `data_out` always shows the word at the current read address, so the **next item to be read is visible before `r_en` is applied**. An item is consumed (the read pointer moves on) only when `r_en` is high and `mem_empty` is low at a `rclk` edge.
- After the first write, `mem_empty` stays high for a few `rclk` cycles (synchronizer delay). After a read from a full FIFO, `mem_full` stays high for a few `wclk` cycles. This is expected.
- Apply `wrst` and `rrst` together at the start and hold them for several cycles of both clocks.

---

## Synchronous vs asynchronous FIFO

| | Synchronous | Asynchronous |
| --- | --- | --- |
| Clocks | One | Two, unrelated |
| Pointer comparison | Direct, same clock | Through Gray code and 2-FF synchronizers |
| Full / empty | Computed from both pointers in one clock | Each flag uses a delayed copy of the other side's pointer |
| Flag latency | None | A few cycles of the receiving clock |
| Extra logic | None | Gray encoder, two synchronizers |
| Typical use | Buffering inside one clock domain | Passing data between clock domains |

---

## Testbenches

Both testbenches are directed tests. They print every change to the console with `$monitor` and write a waveform file `dump.vcd`.

**`tb_syn_FIFO.v`** (depth 8, width 8, one clock of 10 ns) exercises:

- reset
- read while empty (ignored)
- writes until full, and a write while full (ignored)
- reads that free space, followed by new writes
- simultaneous read and write, including at the empty and full boundaries
- draining the FIFO completely
- pointer wraparound
- reset in the middle of operation

**`tb_asy_fifo.v`** (`wclk` period 10 ns, `rclk` period 20 ns) exercises:

- reset of both sides
- read while empty (ignored)
- writes until full, and a write while full (ignored)
- reads that free space, then writes again
- draining the FIFO
- simultaneous read and write when the FIFO is empty (only the write happens) and when it is full (only the read happens)
- pointer wraparound
- reset in the middle of operation

Because the testbenches are not self-checking, read the console output or the waveform to confirm the data comes out in the same order it went in.

---

## How to run

### Icarus Verilog (command line)

Requirements: [Icarus Verilog](https://steveicarus.github.io/iverilog/) (the commands below were run with version 12.0) and optionally GTKWave for waveforms.

Put all the files in one folder, open a terminal there and run:

```bash
# synchronous FIFO
iverilog -o sync_fifo.vvp syn_fifo.v tb_syn_FIFO.v
vvp sync_fifo.vvp

# asynchronous FIFO
iverilog -o async_fifo.vvp asy_top_fifo.v wptr_full.v rptr_empty.v asy_mem.v 2_flipflop_synchronizer.v tb_asy_fifo.v
vvp async_fifo.vvp
```

Each run prints every signal change to the console and writes a waveform file `dump.vcd`. Both testbenches use the same file name, so the second run replaces the first one's waveform. View it with:

```bash
gtkwave dump.vcd
```

Icarus may print a warning that some design elements have no explicit time unit. It is harmless: only the testbenches carry a `timescale`.

### Vivado

1. Create a new RTL project.
2. Add the design files as **design sources** and the testbench as a **simulation source**. Synchronous design: `syn_fifo.v` with `tb_syn_FIFO.v`. Asynchronous design: `asy_top_fifo.v`, `wptr_full.v`, `rptr_empty.v`, `asy_mem.v` and `2_flipflop_synchronizer.v` with `tb_asy_fifo.v`.
3. Set the simulation top to `tb_syn_FIFO` or `tb_asy_fifo` and run **Behavioral Simulation**.
4. For synthesis and implementation, set the design top to `syn_FIFO` or `asy_top_fifo`.

---

## Design notes

- **Pointer width:** each pointer has one more bit than the memory address, so the same address can mean "full" or "empty" and the extra bit tells them apart.
- **Write gating:** a write is allowed only when `w_en & ~mem_full`. The same gated signal enables the memory write and increments the write pointer, so a write while full can never overwrite unread data. In `asy_top_fifo` this is the `write_ok` signal.
- **Registered Gray pointers:** the Gray pointer sent to the other clock domain comes straight from a register, with no logic after it. This keeps the signal glitch-free at the synchronizer input.
- **Reset values:** the write side starts with `mem_full = 0` and the read side with `mem_empty = 1`.
- **Synthesis:** the synchronous FIFO was synthesized and implemented in Vivado with no timing violations reported. Its memory maps to distributed RAM at the default size.

---

## Known limitations

- The synchronous FIFO needs `depth` to be a power of 2 and at least 2. Other values break the pointer wraparound.
- The asynchronous FIFO is fixed at 8-bit data and a depth of 8 (3-bit addresses, 4-bit pointers). Changing the size means editing the widths in `wptr_full.v`, `rptr_empty.v`, `2_flipflop_synchronizer.v` and `asy_mem.v`.
- The testbenches are directed, not self-checking. In the asynchronous testbench some inputs change at the same instant as a clock edge; for a cleaner waveform, drive inputs on the falling edge of each clock.
- Simulation cannot show real metastability. The clock-domain-crossing structure follows the standard Gray-pointer and two-flip-flop method, but the asynchronous FIFO has not yet been checked with Vivado's `report_cdc`.

---

## Future work

- Parameterize the asynchronous FIFO (data width and depth).
- Self-checking testbenches with a scoreboard and randomized read/write traffic, including swapped clock speeds.
- Almost-full and almost-empty flags.
- Run `report_cdc` and a timing check on the asynchronous FIFO, then test on an FPGA board.

---

## Author

**Tirth Andhariya**
LinkedIn: [linkedin.com/in/tirthandhariya](https://www.linkedin.com/in/tirthandhariya/)


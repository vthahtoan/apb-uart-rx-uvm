# UVM Verification of an APB UART RX Peripheral

This SystemVerilog/UVM project verifies an APB peripheral that receives UART frames and exposes the received byte through two registers. The testbench uses directed and constrained-random tests, a scoreboard, functional coverage, and SystemVerilog Assertions (SVA).

## Results

| QuestaSim 2021.2_1, UVM 1.1d | Packets matched | `rx_data_cov` | UVM errors / fatals |
| --- | ---: | ---: | ---: |
| [Directed test](results/apb_uart_directed.log) | 10 / 10 | 100% (10 / 10 bins) | 0 / 0 |
| [Constrained-random test](results/apb_uart_random.log) | 200 / 200 | 60% (6 / 10 bins) | 0 / 0 |

Both logs include the functional coverage report at the end. The directed test exercises all ten receive-data bins. The recorded random run hit six of those bins and matched all 200 packets.

## UART and APB interface

The UART receiver uses a 10 MHz clock at a nominal baud rate of 115200. It receives one start bit, eight data bits in LSB-first order, and one stop bit, with no parity. The APB wrapper holds one pending byte.

| APB access | Behavior |
| --- | --- |
| Read `STATUS` at `0x00` | Return `RX_READY` in bit 0 and preserve the pending byte. |
| Read `RXDATA` at `0x04` | Return the pending byte in bits 7:0 and consume it. Return zero when empty. |
| Any write or an unmapped read | Assert `PSLVERR`. |

APB transfers complete without wait states. If a new byte arrives while a byte is pending, the wrapper keeps the pending byte unless APB consumes it on the same clock edge.

## Verification

```mermaid
flowchart LR
    UART[UART driver] -->|Serial frame| DUT[APB UART RX]
    APB[APB driver] <--> APBIF[APB interface]
    APBIF <-->|APB transfers| DUT
    APBIF --> MON[APB monitor]
    UART -->|Expected byte| SB[Scoreboard]
    MON -->|RXDATA read| SB
    UART --> COV[UART data coverage]
    APBIF --> SVA[APB and register assertions]
```

- The UART driver sends the serial frame and publishes the original byte as the expected value.
- The test polls `STATUS` and reads `RXDATA` through the APB agent. The APB monitor captures completed transfers, and the scoreboard compares successful `RXDATA` reads with the expected bytes.
- SVA checks the APB setup-to-access transition, verifies that reading `STATUS` preserves pending data, and checks that reading `RXDATA` clears `RX_READY` when no new byte arrives on the same edge.

**Directed test.** Send `00`, `FF`, `55`, `AA`, `01`, `80`, `7F`, `FE`, `0F`, and `F0`. Read each byte back through APB.

**Random test.** Send 200 constrained-random bytes and check each byte through APB.

Both tests also check the error response for an unmapped read and a write to `STATUS`.

## Running the tests

From the repository root, load the QuestaSim environment, then run the following commands.

```bash
cd sim
make -f Makefile.apb run TEST=apb_uart_test &&
vcover report -cvg apb_uart_rx.ucdb

make -f Makefile.apb run TEST=apb_uart_random_test &&
vcover report -cvg apb_uart_rx.ucdb
```

Each run compiles the sources and writes `apb_uart_rx.log` and `apb_uart_rx.ucdb` in `sim`. Export the coverage report before the next run replaces the database.

## Repository layout

- [dut/](dut/) contains the [APB wrapper](dut/apb_uart_rx.sv) and [UART receiver](dut/receiver.v).
- [inf/](inf/) contains the APB, UART, and clock/reset interfaces.
- [tb/](tb/) contains the UVM agents, sequences, scoreboard, coverage, and assertions.
- [sim/](sim/) contains the QuestaSim Makefile and Tcl script.
- [results/](results/) contains the directed and random logs.

---

Project by **Võ Thanh Toàn**\
University of Information Technology, VNU-HCM.

# 

# \# Custom 8-bit CPU on FPGA

# 

# A custom 8-bit, multi-cycle microprocessor designed in Verilog and implemented on the Terasic DE10-Lite FPGA.

# 

# The processor implements a custom instruction set architecture (ISA), a register-based datapath, a finite state machine controller, and a real-time VGA dashboard for observing instruction execution and internal processor state.

# 

# \## Processor Specifications

# 

# | Specification | Description |

# |---|---|

# | Architecture | Custom multi-cycle CPU |

# | Data width | 8 bits |

# | Instruction width | 16 bits |

# | General-purpose registers | 4 × 8-bit registers |

# | Program counter | 5 bits |

# | Instruction memory | 32 × 16-bit ROM |

# | Instruction set | 8 instructions |

# | System clock | 50 MHz |

# | Execution modes | Manual and automatic |

# | HDL | Verilog |

# | FPGA | Intel MAX 10 (10M50DAF484C7G) |

# | Development board | Terasic DE10-Lite |

# | Development tools | Quartus Prime Lite, ModelSim/Questa |

# 

# \## Hardware Architecture

# 

# The processor is composed of interconnected hardware modules, separating the datapath, control logic, instruction memory and external interfaces.

# 

# ```mermaid

# flowchart TD

# &#x20;   PC\[Program Counter] --> ROM\[Instruction ROM]

# &#x20;   ROM --> IR\[Instruction Register]

# &#x20;   IR --> CU\[Decoder and Control Unit]

# &#x20;   CU --> RF\[Register File]

# &#x20;   RF --> ALU\[Arithmetic Logic Unit]

# &#x20;   ALU --> WB\[Writeback Logic]

# &#x20;   IR --> WB

# &#x20;   WB --> RF

# &#x20;   CU --> PC

# &#x20;   CU --> WB

# &#x20;   CU --> OUT\[Output Register]

# &#x20;   RF --> OUT

# &#x20;   ALU --> CU

# ```

# 

# \### Arithmetic Logic Unit

# 

# The ALU is an 8-bit combinational circuit supporting four operations selected through a 2-bit control signal.

# 

# | ALU Control | Operation |

# |---|---|

# | `00` | Addition |

# | `01` | Subtraction |

# | `10` | Bitwise AND |

# | `11` | Bitwise OR |

# 

# The ALU also generates a zero flag whenever its result is zero.

# 

# Arithmetic results are represented using 8-bit values, with overflow and underflow wrapping modulo 256.

# 

# \### Register File

# 

# The register file consists of four 8-bit general-purpose registers (R0–R3), providing 32 bits of register storage.

# 

# Features include:

# 

# \- Two independent combinational read ports.

# \- One synchronous write port.

# \- 2-bit register addressing.

# \- Write-enable control.

# \- Synchronous reset.

# \- Register visibility for hardware debugging.

# 

# \### Instruction Memory

# 

# A 32-word, 16-bit instruction ROM stores preloaded machine-code programs. Instructions are retrieved using the 5-bit program counter.

# 

# Two demonstration programs are included:

# 

# 1\. Arithmetic and logical operations.

# 2\. A countdown loop using conditional branching.

# 

# The arithmetic program begins at address 0, while the countdown program begins at address 16.

# 

# \### Program Counter

# 

# The 5-bit program counter determines the address of the next instruction to be fetched from instruction memory.

# 

# During normal sequential execution, the program counter increments after each completed instruction.

# 

# Conditional branch instructions can replace the program counter with a specified destination address. A HALT instruction stops execution and preserves the current program counter.

# 

# \### Control Unit

# 

# Instruction execution is controlled by a finite state machine.

# 

# ```mermaid

# stateDiagram-v2

# &#x20;   \[\*] --> FETCH

# &#x20;   FETCH --> FETCH: Wait for execution request

# &#x20;   FETCH --> DECODE: Execution request

# &#x20;   DECODE --> EXECUTE

# &#x20;   EXECUTE --> WRITEBACK

# &#x20;   WRITEBACK --> FETCH: Continue

# &#x20;   WRITEBACK --> HALT: HALT instruction

# &#x20;   HALT --> HALT

# &#x20;   HALT --> FETCH: Reset

# ```

# 

# Each instruction progresses through four execution stages:

# 

# 1\. \*\*Fetch:\*\* Retrieve and store the instruction from ROM.

# 2\. \*\*Decode:\*\* Extract the opcode, register addresses and immediate value.

# 3\. \*\*Execute:\*\* Perform the requested operation and prepare the result.

# 4\. \*\*Writeback:\*\* Commit results, update the program counter and complete the instruction.

# 

# The HALT state prevents further instruction execution until the processor is reset.

# 

# \## Instruction Set Architecture

# 

# The processor implements a custom instruction set architecture consisting of eight instructions.

# 

# Each instruction occupies 16 bits.

# 

# ```text

# &#x20;15          12 11    10 9      8 7                     0

# +--------------+--------+--------+-----------------------+

# |    Opcode    |   Rd   |   Rs   |       Immediate       |

# +--------------+--------+--------+-----------------------+

# &#x20;     4 bits     2 bits   2 bits          8 bits

# ```

# 

# \- \*\*Opcode:\*\* Identifies the instruction.

# \- \*\*Rd:\*\* Destination or operand register.

# \- \*\*Rs:\*\* Source register.

# \- \*\*Immediate:\*\* Constant value or branch destination.

# 

# \### Supported Instructions

# 

# | Opcode | Mnemonic | Operation |

# |---|---|---|

# | `0001` | LDI Rd, imm | Load immediate into Rd |

# | `0010` | ADD Rd, Rs | Rd = Rd + Rs |

# | `0011` | SUB Rd, Rs | Rd = Rd - Rs |

# | `0100` | AND Rd, Rs | Rd = Rd \& Rs |

# | `0101` | OR Rd, Rs | Rd = Rd \\| Rs |

# | `0110` | JNZ Rd, addr | Branch if Rd is nonzero |

# | `0111` | OUT Rd | Copy Rd to the output register |

# | `1000` | HALT | Stop instruction execution |

# 

# Conditional branching directly evaluates the selected register rather than relying on the stored ALU zero flag.

# 

# The complete instruction set documentation is available in \[docs/isa.md](docs/isa.md).

# 

# \## Example Programs

# 

# \### Program 1 — Arithmetic and Logic

# 

# Demonstrates immediate loading, arithmetic, bitwise operations and output generation.

# 

# ```asm

# 00: LDI R0, 5

# 01: LDI R1, 3

# 02: ADD R0, R1

# 03: OUT R0

# 04: AND R0, R1

# 05: OUT R0

# 06: OR R0, R1

# 07: OUT R0

# 08: HALT

# ```

# 

# Expected hexadecimal output:

# 

# ```text

# 08 00 03

# ```

# 

# \### Program 2 — Countdown

# 

# Demonstrates subtraction, conditional branching and repeated instruction execution.

# 

# ```asm

# 16: LDI R0, 9

# 17: LDI R1, 1

# 18: OUT R0

# 19: SUB R0, R1

# 20: JNZ R0, 18

# 21: OUT R0

# 22: HALT

# ```

# 

# Expected hexadecimal output:

# 

# ```text

# 09 08 07 06 05 04 03 02 01 00

# ```

# 

# The JNZ instruction repeatedly redirects the program counter to address 18 until R0 reaches zero.

# 

# \## FPGA Interface

# 

# The DE10-Lite's onboard peripherals provide direct control and observation of the processor.

# 

# | Peripheral | Function |

# |---|---|

# | KEY0 | Reset processor |

# | KEY1 | Execute one instruction in manual mode |

# | SW0 | Select manual or automatic execution |

# | SW1 | Select program before reset |

# | HEX0–HEX1 | Display hexadecimal output |

# | LEDR4–LEDR0 | Program counter |

# | LEDR5 | Zero flag |

# | LEDR6 | Halt flag |

# | LEDR7 | Execution mode |

# | LEDR8 | Program selection |

# 

# \### Manual Execution

# 

# Each press of KEY1 initiates one complete instruction, allowing individual instructions to be examined as they execute.

# 

# Push-button synchronization, debouncing and edge detection are implemented to prevent unintended repeated instruction execution.

# 

# \### Automatic Execution

# 

# Automatic execution uses a clock-cycle counter to periodically generate instruction execution pulses.

# 

# The processor continues to operate using the 50 MHz system clock, while execution requests are generated at a slower rate for human observation.

# 

# This avoids the need to generate a separate slow CPU clock.

# 

# \## VGA Debug Dashboard

# 

# The FPGA generates a 640 × 480 VGA interface that displays the processor's internal state in real time.

# 

# The dashboard includes:

# 

# \- Active program.

# \- Execution mode.

# \- Program counter.

# \- Last completed instruction and operands.

# \- Contents of all four general-purpose registers.

# \- Output register.

# \- Zero and halt flags.

# \- Processor execution status.

# 

# Characters are rendered using an 8 × 16 bitmap font, scaled to 16 × 32 pixels, with white text on a dark teal background.

# 

# \### VGA Architecture

# 

# ```mermaid

# flowchart TD

# &#x20;   CPU\[8-bit CPU] --> SNAP\[CPU State Snapshot]

# &#x20;   SNAP --> DISP\[CPU Display]

# &#x20;   CLK\[50 MHz System Clock] --> PLL\[PLL]

# &#x20;   PLL --> VGA\[VGA Controller]

# &#x20;   VGA --> DISP

# &#x20;   DISP --> TEXT\[Text Renderer]

# &#x20;   VGA --> TEXT

# &#x20;   FONT\[Bitmap Font ROM] --> TEXT

# &#x20;   TEXT --> RGB\[RGB Output]

# &#x20;   VGA --> SYNC\[Horizontal and Vertical Sync]

# &#x20;   RGB --> MON\[Monitor]

# &#x20;   SYNC --> MON

# ```

# 

# The VGA subsystem is divided into four main components:

# 

# \- \*\*VGA controller:\*\* Generates synchronization signals and pixel coordinates.

# \- \*\*CPU display:\*\* Converts processor state into ASCII dashboard content.

# \- \*\*Font ROM:\*\* Stores bitmap representations of ASCII characters.

# \- \*\*Text renderer:\*\* Determines whether an individual pixel belongs to a character.

# 

# \### Clock-Domain Crossing

# 

# The CPU operates in the 50 MHz system clock domain, while VGA rendering operates in a separate pixel clock domain generated using a PLL.

# 

# A request-and-acknowledgement mechanism transfers consistent processor-state snapshots between the two clock domains.

# 

# Snapshots are captured when the processor is between instructions or halted. The displayed state is updated at frame boundaries to maintain a stable visualization.

# 

# \## Repository Structure

# 

# ```text

# 8bit-cpu-fpga/

# ├── README.md

# ├── .gitignore

# ├── docs/

# │   └── isa.md

# └── quartus/

# &#x20;   ├── 8bit\_cpu.qpf

# &#x20;   ├── top.qsf

# &#x20;   ├── alu.v

# &#x20;   ├── alu\_tb.v

# &#x20;   ├── register\_file.v

# &#x20;   ├── register\_file\_tb.v

# &#x20;   ├── instruction\_rom.v

# &#x20;   ├── cpu\_core.v

# &#x20;   ├── cpu\_core\_tb.v

# &#x20;   ├── cpu\_top.v

# &#x20;   ├── cpu\_display.v

# &#x20;   ├── text\_renderer.v

# &#x20;   ├── font\_rom.v

# &#x20;   ├── vga\_controller.v

# &#x20;   └── pll.v

# ```

# 

# \### Hardware Modules

# 

# | File | Responsibility |

# |---|---|

# | `alu.v` | Arithmetic and logical operations |

# | `register\_file.v` | General-purpose register storage |

# | `instruction\_rom.v` | Program storage |

# | `cpu\_core.v` | Processor datapath and control FSM |

# | `cpu\_top.v` | FPGA integration, input controls and clock-domain crossing |

# | `cpu\_display.v` | Dynamic dashboard content generation |

# | `text\_renderer.v` | Character-to-pixel rendering |

# | `font\_rom.v` | ASCII bitmap font storage |

# | `vga\_controller.v` | VGA timing and synchronization |

# | `pll.v` | VGA pixel clock generation |

# 

# \### Project and Configuration Files

# 

# | File | Responsibility |

# |---|---|

# | `8bit\_cpu.qpf` | Quartus project configuration |

# | `top.qsf` | FPGA device and pin assignments |

# | `docs/isa.md` | Instruction set documentation |

# 

# \## Verification

# 

# The processor was verified through behavioral simulation and physical FPGA testing.

# 

# Individual hardware modules were tested before integration into the complete processor.

# 

# \### ALU Verification

# 

# | Operation | Inputs | Expected Result | Zero Flag |

# |---|---|---|---|

# | ADD | 05 + 03 | 08 | 0 |

# | ADD overflow | FF + 01 | 00 | 1 |

# | SUB | 09 - 01 | 08 | 0 |

# | SUB underflow | 00 - 01 | FF | 0 |

# | AND | AA \& 55 | 00 | 1 |

# | OR | AA OR 55 | FF | 0 |

# 

# All six ALU test cases passed in behavioral simulation.

# 

# \### Register File Verification

# 

# The register file testbench verifies:

# 

# \- Register write and read operations.

# \- Independent read ports.

# \- Write-enable behavior.

# \- Reset behavior.

# 

# \### CPU Integration Verification

# 

# The complete CPU was simulated using both demonstration programs.

# 

# Verified functionality includes:

# 

# \- Instruction decoding and execution.

# \- Arithmetic and logical operations.

# \- Conditional branching.

# \- Countdown loop execution.

# \- Output register updates.

# \- Halt behavior.

# 

# Both demonstration programs passed the CPU integration testbench.

# 

# \### Hardware Validation

# 

# Following behavioral verification, the design was synthesized, compiled and programmed onto the physical DE10-Lite FPGA.

# 

# Hardware testing demonstrated:

# 

# \- Manual instruction execution.

# \- Automatic instruction execution.

# \- Program selection.

# \- Processor reset.

# \- Arithmetic and countdown programs.

# \- Seven-segment output.

# \- LED status indicators.

# \- Live VGA register and instruction visualization.

# 

# \## Running the Project

# 

# \### FPGA Implementation

# 

# Clone the repository:

# 

# ```bash

# git clone https://github.com/johnninan117/8bit-cpu-fpga.git

# cd 8bit-cpu-fpga

# ```

# 

# 1\. Open `quartus/8bit\_cpu.qpf` in Quartus Prime.

# 2\. Verify that the selected device is `10M50DAF484C7G`.

# 3\. Compile the project.

# 4\. Connect a DE10-Lite board using USB-Blaster.

# 5\. Program the FPGA using the generated `.sof` programming file.

# 6\. Select a program using SW1 and reset the CPU using KEY0.

# 7\. Execute instructions using KEY1 or enable automatic execution using SW0.

# 

# An external VGA monitor can optionally be connected to view the processor dashboard.

# 

# \### Simulation

# 

# The repository includes three behavioral testbenches:

# 

# \- `alu\_tb.v`

# \- `register\_file\_tb.v`

# \- `cpu\_core\_tb.v`

# 

# To simulate the complete CPU using ModelSim or Questa, navigate to the `quartus/` directory and execute:

# 

# ```tcl

# vlib work

# vlog alu.v register\_file.v instruction\_rom.v cpu\_core.v cpu\_core\_tb.v

# vsim work.cpu\_core\_tb

# add wave -r /\*

# run -all

# ```

# 

# The testbench executes both demonstration programs and checks the expected processor behavior.

# 

# Individual ALU and register file testbenches can also be compiled and executed independently.

# 

# \## External Resources

# 

# \- \*\*VGA controller:\*\* Existing VGA timing controller compiled by M. Hildebrand.

# \- \*\*Bitmap font:\*\* \[Spleen 8×16](https://github.com/fcambus/spleen), by Frederic Cambus, distributed under the BSD-2-Clause license.

# \- \*\*PLL:\*\* Generated using Quartus IP tools.

# 

# The custom instruction set, processor architecture, datapath, control logic and VGA dashboard integration were developed for this project.

# 

# \## Current Limitations

# 

# \- Programs are stored in read-only instruction memory.

# \- Instructions cannot be loaded dynamically without recompilation.

# \- Instruction memory is limited to 32 words.

# \- No dedicated data memory.

# \- No load/store instructions.

# \- No interrupt handling or stack support.

# \- No pipelining.

# 

# These limitations reflect the initial scope of the processor and provide opportunities for architectural extensions.

# 

# \## Future Development

# 

# \### Processor Extensions

# 

# \- \[ ] Writable instruction memory

# \- \[ ] External program loading through UART

# \- \[ ] Python-based assembler

# \- \[ ] Expanded instruction set

# \- \[ ] Load/store instructions and data memory

# \- \[ ] Automated regression testing

# 

# \### ASIC Development

# 

# \- \[ ] Separate CPU RTL from FPGA-specific peripheral logic

# \- \[ ] Develop a technology-independent processor interface

# \- \[ ] Perform ASIC synthesis

# \- \[ ] Evaluate timing, area and power

# \- \[ ] Physical design and layout verification

# \- \[ ] Silicon tapeout and hardware validation

# 

# The long-term objective is to extend the FPGA-validated processor into a standalone, externally programmable integrated circuit.

# 

# \## Author

# 

# John Ninan




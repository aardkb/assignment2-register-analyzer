Assignment 2: Register and Memory Operations Analyzer
# A. Project Overview
This is a small x86-64 assembly program (src/register_analyzer.asm, written for NASM) that explores how the CPU uses registers, calculates memory addresses, updates processor flags, and performs bitwise operations. The program runs experiments with partial register writes (AL, AX, EAX), tests different addressing modes on an array of numbers, triggers flags like ZF, CF, SF, and OF, and runs AND, OR, XOR, and NOT instructions. It prints no output to the console, so all values and flags are checked in the SASM debugger.

# B. Register Organization
General-purpose registers
General-purpose registers are fast storage inside the CPU used for math, data movement, and holding memory addresses:

RAX (32-bit: EAX, 16-bit: AX, high 8-bit: AH, low 8-bit: AL) — Accumulator register. Used for main arithmetic calculations and function return values.
RBX (32-bit: EBX, 16-bit: BX, high 8-bit: BH, low 8-bit: BL) — Base register. Often used to store a base memory address, such as the start of an array.
RCX (32-bit: ECX, 16-bit: CX, high 8-bit: CH, low 8-bit: CL) — Counter register. Used as a counter for loops, string operations, and bit shifts.
RDX (32-bit: EDX, 16-bit: DX, high 8-bit: DH, low 8-bit: DL) — Data register. Helps with multiplication, division (holds the remainder), and extra data.
Other registers (RSI, RDI, R8–R15) — Used for copying data between memory locations (source and destination indexes), passing function arguments, and storing temporary values.
Register experiment
For RAX = 0x123456789ABCDEF0, the sub-registers are EAX = 0x9ABCDEF0, AX = 0xDEF0, AH = 0xDE, and AL = 0xF0.

Initial value: RAX = 0x123456789ABCDEF0
After mov al, 0x55: RAX = 0x123456789ABCDE55
After mov ax, 0x1122: RAX = 0x123456789ABC1122
After mov eax, 0xAABBCCDD: RAX = 0x00000000AABBCCDD
When you write to AL (8-bit) or AX (16-bit), the CPU only replaces the lowest 8 or 16 bits of RAX, and all the other upper bits stay the same. When you write to EAX (32-bit), the CPU puts the new value into the lower 32 bits and automatically sets the upper 32 bits to zero. This is a standard x86-64 hardware rule designed to avoid partial register stalls and keep 32-bit code clean on 64-bit processors.

Task 1 values | Initial RAX | After AL | After AX | After EAX

Special-purpose registers
  RIP (Instruction Pointer): Holds the memory address of the next instruction the CPU will run.
  RFLAGS (Processor Flags): Stores status bits (like Zero, Carry, Sign, Overflow) that show the result of the last operation.
  RSP (Stack Pointer): Points to the current top of the stack in memory.
  RBP (Base Pointer): Points to the base of the current function's stack frame to help find local variables.
  CS (Code Segment): Points to the segment of memory where the executable code is stored.
  DS (Data Segment): Points to the segment of memory where program data and variables are kept.
  SS (Stack Segment): Points to the segment of memory used for the stack.
  ES (Extra Segment): An extra data segment pointer, mainly used for string or memory-copy operations.
In the debugger, one mov rax, 0x123456789ABCDEF0 instruction moved RIP from 0x401505 to 0x40150F, while RSP stayed 0x60FE68. RIP increased by 10 bytes (0x40150F - 0x401505 = 0x0A) because that mov instruction takes 10 bytes in memory, and after running it, the CPU moved RIP to the next instruction. RSP did not change because this mov only writes a constant into RAX and does not push or pop anything on the stack.

# C. Addressing Modes
  Register (mov rax, rbx): Source is RBX, destination is RAX, value is 250.
  Immediate (mov rcx, 100): Source is 100, destination is RCX, value is 100.
  Immediate (mov rdx, 0x1234): Source is 0x1234, destination is RDX, value is 0x1234.
  Direct (mov rax, [numbers]): Source is memory, destination is RAX, value is 10.
  Register indirect (mov rax, [rbx]): Source is memory, destination is RAX, value is 10.
  Based-indexed (mov rax, [rbx + rcx*8], rcx = 2): Source is memory, destination is RAX, value is 30.
  Displacement (mov rax, [rbx + 8]): Source is memory, destination is RAX, value is 20.
  Indexed + displacement (mov rax, [rbx + rcx*8 + 8], rcx = 1): Source is memory, destination is RAX, value is 30.
  Indexed + displacement (mov rax, [rbx + rcx*8 + 16], rcx = 2): Source is memory, destination is RAX, value is 50.
Effective address = base + index × scale + displacement

Register copies a value directly from one register to another; Immediate puts a fixed number straight into a register; Direct reads from a fixed label address in memory; Register indirect uses a register as a pointer to memory; Displacement adds a fixed byte offset; and Based-indexed combines a base address, an index, and a multiplier to reach array elements. Base is the starting address of the array (rbx). Index is the element number (rcx). Scale is the size of one element in bytes—here it is 8 because each number in the numbers array is a 64-bit quadword (dq), which takes 8 bytes in memory. Displacement is a fixed extra offset in bytes added to the address.

Example calculation: For mov rax, [rbx + rcx*8 + 8] with rcx = 1, the CPU calculates address = rbx + (1 * 8) + 8 = rbx + 16. That skips the first two 8-byte elements (10 at offset 0 and 20 at offset 8) and loads the third element (30) into RAX.

Register and immediate | Addressing results | Declared variables

# D. Processor Flags
  ZF (Zero Flag): Set to 1 if the result of an operation is zero; otherwise 0.
  CF (Carry Flag): Set to 1 if there is a carry out or borrow in unsigned arithmetic; otherwise 0.
  SF (Sign Flag): Copies the highest (sign) bit of the result, so it is 1 when the result looks negative in signed form.
  OF (Overflow Flag): Set to 1 if the result is too large or too small for a signed number and flips to the wrong sign.
Results of the flag operations:

  25 − 25 = 0 (ZF=1, CF=0, SF=0, OF=0): The result is exactly zero, so ZF = 1. There is no borrow, the result is not negative, and there is no overflow.
  3 − 5 = 0xFFFE (16-bit) (ZF=0, CF=1, SF=1, OF=0): The result is not zero (ZF = 0). In unsigned math, subtracting a bigger number from a smaller one requires a borrow, so CF = 1. The top bit is 1 (0xFFFE is -2 in signed form), so SF = 1. Signed overflow did not happen (OF = 0), because -2 fits in 16 bits.
  127 + 1 = 0x80 (8-bit) (ZF=0, CF=0, SF=1, OF=1): The result is not zero (ZF = 0). In unsigned math, 127 + 1 = 128 fits easily in a byte, so CF = 0. In signed 8-bit math, the maximum positive number is +127, so adding 1 wraps around to -128 (0x80). Because the top bit is now 1, SF = 1, and because adding two positive numbers gave a negative result, OF = 1.
Signed overflow vs. unsigned carry: CF is for unsigned numbers (the result went below 0 or above the max unsigned value). OF is for signed numbers (the result crossed the sign boundary and ended up with the wrong +/− sign).

Zero Flag | Carry and Sign Flags | Overflow Flag

# E. Bitwise Operations
  AND: 0x3C (00111100) AND 0x0F (00001111) = 0x0C (00001100). It keeps a bit as 1 only if both operands have 1 in that position. With mask 0x0F, it clears the upper 4 bits and keeps the lower 4 bits.
  OR: 0x3C (00111100) OR 0x0F (00001111) = 0x3F (00111111). It sets a bit to 1 if at least one operand has 1. With 0x0F, it forces the lower 4 bits to 1 while leaving the upper 4 bits unchanged.
  XOR: 0x3C (00111100) XOR 0x0F (00001111) = 0x33 (00110011). It sets a bit to 1 if the two bits are different, and 0 if they are the same. With 0x0F, it leaves the upper 4 bits alone and flips the lower 4 bits.
  NOT: NOT 0x3C (00111100) = 0xC3 (11000011). It flips every single bit (0 becomes 1, 1 becomes 0).
Why NOT does not change flags: By design in the x86 architecture, NOT is purely a bit-inversion operation and does not perform arithmetic or logical comparisons, so the CPU leaves all flags in RFLAGS untouched.

AND | OR | XOR | NOT | Bitwise results in memory

# F. Instructions to Compile and Run
1. Install SASM (it includes NASM and GDB).
2. In the SASM settings, open the build tab, choose NASM and the x64 mode.
3. Open src/register_analyzer.asm.
4. Build the program (Ctrl+F9) and run it (F9). It prints no output.
5. To inspect it, set breakpoints, start debugging (F5), and enable the register and memory views.
G. Reflection
In this assignment I got a much clearer picture of how the CPU actually works under the hood. I learned that writing to AL or AX only changes part of RAX, while writing to EAX clears the upper 32 bits automatically. I also saw how the CPU calculates memory addresses using the base + index * scale + displacement formula, and how it uses RFLAGS to track zero results, borrows, signs, and signed overflows after arithmetic.

# G. Reflection
In this assignment I got a much clearer picture of how the CPU actually works under the hood. I learned that writing to AL or AX only changes part of RAX, while writing to EAX clears the upper 32 bits automatically. I also saw how the CPU calculates memory addresses using the base + index * scale + displacement formula, and how it uses RFLAGS to track zero results, borrows, signs, and signed overflows after arithmetic.
Bitwise operations (AND, OR, XOR, NOT) are very useful in low-level programming for masking, setting, and flipping individual bits—for example, when working with hardware registers, permissions, or flags. The hardest part at first was keeping track of the difference between unsigned carry (CF) and signed overflow (OF), and calculating the exact byte offsets when reading array elements from memory in the debugger.

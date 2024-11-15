library IEEE;
use IEEE.std_logic_1164.all;

entity controlUnit is
    port(
        opcode: in std_logic_vector(5 downto 0);--first 6 bits of instruction
        func: in std_logic_vector(5 downto 0);--function input, needed to decode jr ins
        aluSrc: out std_logic; --use immediate control value or register for source B of ALU
        aluControl: out std_logic_vector(3 downto 0);--4 lsb of opcode except for lui which is sll
        memToReg: out std_logic; --write from memory to a register
        regToMem: out std_logic; --write from a register to memory
        regWriteEn: out std_logic; --if an instruction writes a register
        regDst: out std_logic; --0= rt 1= rd as the write location for a register
        branch: out std_logic; --if an instruction wants a branch check
        jump: out std_logic; --if an instruction wants to jump to an immediate value
        jumpReg: out std_logic; --if a register value should be loaded into PC directly
        lui: out std_logic; --if the immediate value should be sll 16 before load
        extensionT: out std_logic; --0 if sign extension and 1 if zero extension
        branchInv: out std_logic; -- invert the zero bit for bne
        HALT: out std_logic; --stop running code
        JAL: out std_logic; --JAL FFS
        PCtoReg: out std_logic); --save the PC to a register for the JAL ins
end controlUnit;

architecture mixed of controlUnit is


    signal branchINS,jumpINS,rINS,swINS,lwINS,jr,luiSig,syscall: std_logic;
    signal s_HALT: std_logic;

begin


    --regDst is only set on R-type instructions therefore the nand statement of doom works

    rINS <= (not opcode(5)) and (not opcode(4)) and (not opcode(3)) and (not opcode(2)) and (not opcode(1)) and (not opcode(0));
    swINS <= opcode(5) and opcode(3); --the only instruction with both bit 5 and 3 set is sw
    lwINS <= opcode(5) and (not opcode(3)); -- the only instruction with both 5 and not 3
    jumpIns <= opcode(1) and (not opcode(5)) and (not opcode(3));
    branchIns <= opcode(2) and not opcode(3);
    jr <= rINS and (func(3) and not func(1));
    JAL <= (not opcode(5)) and (not opcode(4)) and (not opcode(3)) and (not opcode(2)) and opcode(1) and opcode(0);
    luiSig <= opcode(0) and opcode(1) and opcode(2) and opcode(3);
    syscall <= (not func(5)) and (not func(4)) and func(3) and func(2) and (not func(1)) and (not func(0)) and rINS;
    s_HALT <= ((not opcode(5)) and opcode(4) and (not opcode(3)) and opcode(2) and (not opcode(1)) and (not opcode(0))) and (not syscall); --halt only on halt

    HALT <= s_HALT;
    branchInv <= branchINS and opcode(0) and (not syscall);
    extensionT <= opcode(3) and opcode(2) and (not syscall);
    aluSrc <= rINS nor branchINS;--jump instructions don't use ALU so we don't care and R-ins + branch instructions use reg loads
    aluControl <= opcode(3 downto 0);
    memToReg <= lwINS and (not syscall);
    regToMem <= swINS and (not syscall);
    regWriteEn <= not(jr or branchIns or swINS or (jumpINS and not opcode(0))) and (not syscall);
    regDst <= rINS and (not syscall); -- only set on r-type
    branch <= branchIns and (not syscall) and (not s_HALT); -- only on branch register
    jump <= jumpIns and (not syscall); --only on jump register
    jumpReg <= jr and (not syscall);--only on jump to register
    lui <= luiSig and (not syscall); --only active on lui
    PCtoReg <= jumpIns and opcode(0) and (not syscall);

end mixed;
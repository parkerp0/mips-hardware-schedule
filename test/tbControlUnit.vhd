library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tbControlUnit is
end tbControlUnit;

architecture behavioral of tbControlUnit is

    component controlUnit is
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
        PCtoReg: out std_logic); --save the PC to a register for the JAL ins
end component;

    signal opcode: std_logic_vector(5 downto 0);
    signal func: std_logic_vector(5 downto 0);
    signal aluSrc: std_logic;
    signal aluControl: std_logic_vector(3 downto 0);
    signal memToReg: std_logic;
    signal regToMem: std_logic;
    signal regWriteEn: std_logic;
    signal regDst: std_logic;
    signal branch: std_logic;
    signal jump: std_logic;
    signal jumpReg: std_logic;
    signal lui: std_logic;
    signal PCtoReg: std_logic;
    signal extensionT: std_logic;
    signal branchInv: std_logic;
    signal HALT: std_logic;    

begin

    DUT:controlUnit
    port map(
        opcode => opcode,
        func => func,
        aluSrc => aluSrc,
        aluControl => aluControl,
        memToReg => memToReg,
        regToMem => regToMem,
        regWriteEn => regWriteEn,
        regDst => regDst,
        branch => branch,
        jump => jump,
        jumpReg => jumpReg,
        lui => lui,
        extensionT => extensionT,
        branchInv => branchInv,
        HALT => HALT,
        PCtoReg => PCtoReg);

    TB:process begin
    
        opcode <= "000000";
        func <= "000000";
        wait for 10 ns; -- generic r-type

        func<= "001000"; 
        wait for 10 ns; -- jr
        func<= "000000";

        opcode<="000010";
        wait for 10 ns; -- j
        opcode<="000011";
        wait for 10 ns; -- jal
        opcode<="000100";
        wait for 10 ns; -- beq
        opcode<="000101";
        wait for 10 ns; --bne
        opcode<="001000";
        wait for 10 ns; --addi
        opcode<="001001";
        wait for 10 ns; --addiu
        opcode<="001010";
        wait for 10 ns; --slti
        opcode<="001100";
        wait for 10 ns; --andi
        opcode<="001101";
        wait for 10 ns; --ori
        opcode<="001110";
        wait for 10 ns; --xori
        opcode<="001111";
        wait for 10 ns; --lui
        opcode<="100011";
        wait for 10 ns; --lw
        opcode<="101011";
        wait for 10 ns; --sw
        opcode<="010100";
        wait for 10 ns; --HALT


    end process;


end behavioral;

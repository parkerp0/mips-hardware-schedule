library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tbFetchModule is
    generic(gCLK_HPER : time := 1 ns);
end tbFetchModule;

architecture behavioral of tbFetchModule is
  
    component fetchModule is
    port(
        i_W: in std_logic; --YOU FORGOT TO FUCKING PUT A WRITE SIGNAL TO YOUR REGISTER --it's fixed at one you muppet
        jumpAddr: in std_logic_vector(25 downto 0);
        branchAddr: in std_logic_vector(15 downto 0); --offset address for adding to the branch
        jr: in std_logic_vector(31 downto 0); --for writing a register into PC
        --both branch and jump addr will be implicitly sll 2 to complete mem align
        branchSel: in std_logic; 
        --in current design and gate with zero output of alu is not internal to the fetch logic
        jumpSel: in std_logic; --0= other 1= use jump
        jrSel: in std_logic; -- 0= other 1= use register for pc
        iClk: in std_logic;
        iRst: in std_logic;
        pcOut: out std_logic_vector(31 downto 0);--for IMEM
        pcOutInc: out std_logic_vector(31 downto 0);--JAL instruction support also needed
        nextInstAddr: out std_logic_vector(31 downto 0)
        --debug port for reading the state easily on a testbench
    );
    end component;


    constant CLK_PER: time := gCLK_HPER * 2;
    signal i_W: std_logic;
    signal jumpAddr: std_logic_vector(31 downto 0);
    signal branchAddr: std_logic_vector(15 downto 0);
    signal jr: std_logic_vector(31 downto 0);
    signal branchSel: std_logic;
    signal jumpSel: std_logic;
    signal jrSel: std_logic;
    signal iClk: std_logic;
    signal iRst: std_logic;
    signal pcOut: std_logic_vector(31 downto 0);
    signal pcOutInc: std_logic_vector(31 downto 0);
    --signal nextInstAddr: std_logic_vector(31 downto 0);

begin
    DUT: fetchModule
    port map(
        i_W => i_W,
        jumpAddr => jumpAddr(25 downto 0),
        branchAddr => branchAddr,
        jr => jr,
        branchSel => branchSel,
        jumpSel => jumpSel,
        jrSel => jrSel,
        iClk => iClk,
        iRst => iRst,
        pcOut => pcOut,
        pcOutInc => pcOutInc,
        nextInstAddr => open);

    clkProcess: process begin
        iClk <= '0';
        wait for gCLK_HPER;
        iClk <= '1';
        wait for gCLK_HPER;
    end process;

    TB:process begin

        i_W <= '1';
        jr <= x"00000000";
        jumpAddr <= x"00000000";
        branchAddr <= x"0000";
        jrSel <= '0';
        branchSel <= '0';
        jumpSel <= '0';
        iRst <= '1';
        wait for CLK_PER; --wipe out the PC and set at zero
        iRst <= '0';



        jr <= x"00000000";
        jumpAddr <= x"00000000";
        branchAddr <= x"0000";
        jrSel <= '0';
        branchSel <= '0';
        jumpSel <= '0';
        wait for CLK_PER * 4; --test for normal increamentation

        jr <= x"FFFFFFFF";
        jumpAddr <= x"FFFFFFFF";
        branchAddr <= x"FFFF";
        jrSel <= '0';
        branchSel <= '0';
        jumpSel <= '0';
        wait for CLK_PER; --test for normal function/ make sure the muxes are wired correctly

        jr <= x"00000000";
        jumpAddr <= x"00000000";
        branchAddr <= x"000F";
        jrSel <= '0';
        branchSel <= '1';
        jumpSel <= '0';
        wait for CLK_PER; --test for normal branch behaviour

        jr <= x"00000000";
        jumpAddr <= x"00000000";
        branchAddr <= x"0000";
        jrSel <= '0';
        branchSel <= '0';
        jumpSel <= '1';
        wait for CLK_PER; --test for normal jump behaviour

        jr <= x"00000000";
        jumpAddr <= x"00000008";
        branchAddr <= x"000F";
        jrSel <= '0';
        branchSel <= '1';
        jumpSel <= '1';
        wait for CLK_PER; --test for the jump override

        jr <= x"0000FFFF"; --allow for the offset and throw out the top 2 bits
        jumpAddr <= x"00000000";
        branchAddr <= x"0000";
        jrSel <= '1';
        branchSel <= '0';
        jumpSel <= '0';
        wait for CLK_PER; --test for register Jump

        jr <= x"000000FF";
        jumpAddr <= x"00000000";
        branchAddr <= x"0000";
        jrSel <= '1';
        branchSel <= '1';
        jumpSel <= '1';
        wait for CLK_PER; --test for the register Jump override

        jr <= x"00000000";
        jumpAddr <= x"FFFFFFFF";
        branchAddr <= x"0000";
        jrSel <= '0';
        branchSel <= '0';
        jumpSel <= '1';
        wait for CLK_PER; --test a rollover

    end process;

end architecture;

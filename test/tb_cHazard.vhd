library IEEE;
use IEEE.std_logic_1164.all;

entity tb_cHazard is
    generic(gCLK_HPER   : time := 50 ns);
end tb_cHazard;

architecture behavioral of tb_cHazard is

    component cHazard is
        port(
            i_PC: in std_logic_vector(31 downto 0); --increamented PC
            i_finalTarget: in std_logic_vector(31 downto 0);--calculated target to go to the PC
            i_jump: in std_logic;--decoded jump signal from ID
            i_branch: in std_logic;--decoded branch signal from ID
            i_jr: in std_logic;--decoded jr signal from ID
            i_jal: in std_logic;--decoded JAL signal from ID
            i_clk: in std_logic; --clock input for delay of signals
            o_IF_stall: out std_logic;--route to an and gate to stop updating PC--assume sync flushes for ease of use
            o_IF_flush: out std_logic;--+0 cycles from hazard
            o_ID_flush: out std_logic;--+1 cycle from hazard
            o_EX_flush: out std_logic;--+2 cycle from hazard
            o_MEM_flush: out std_logic);--+3 cycle from hazard
    end component;

    constant cCLK_PER  : time := gCLK_HPER * 2;

    signal i_PC: std_logic_vector(31 downto 0);
    signal i_finalTarget: std_logic_vector(31 downto 0);
    signal i_jump: std_logic;
    signal i_branch: std_logic;
    signal i_jr: std_logic;
    signal i_jal: std_logic;
    signal i_clk: std_logic;
    signal o_IF_stall: std_logic;
    signal o_IF_flush: std_logic;
    signal o_ID_flush: std_logic;
    signal o_EX_flush: std_logic;
    signal o_MEM_flush: std_logic;

    begin

    DUT: cHazard port map(
        i_PC => i_PC,
        i_finalTarget => i_finalTarget,
        i_jump => i_jump,
        i_branch => i_branch,
        i_jr => i_jr,
        i_jal => i_jal,
        i_clk => i_clk,
        o_IF_stall => o_IF_stall,
        o_IF_flush => o_IF_flush,
        o_ID_flush => o_ID_flush,
        o_EX_flush => o_EX_flush,
        o_MEM_flush => o_MEM_flush);

    CLOCK: process
    begin
        i_clk <= '0';
        wait for gCLK_HPER;
        i_clk <= '1';
        wait for gCLK_HPER;
    end process;

    TB: process
    begin
        i_PC <= x"00000000";
        i_finalTarget <= x"00000000";
        i_jump <= '0';
        i_branch <= '0';
        i_jr <= '0';
        i_jal <= '0';
        wait for cCLk_PER * 5;
        i_jr <= '1';
        wait for cClk_PER;
        i_jr <= '0';
        wait for cClk_PER * 5;
    end process;


    end behavioral;
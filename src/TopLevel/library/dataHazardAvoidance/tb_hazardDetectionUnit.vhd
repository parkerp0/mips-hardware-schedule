library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_hazardDetectionUnit is
    generic(gCLK_HPER : time := 10 ns);
end tb_hazardDetectionUnit;

architecture structural of tb_hazardDetectionUnit is
  
    component hazardDetectionUnit is
        port (
        i_ID_regRs  : in std_logic_vector(4 downto 0);
        i_ID_regRt  : in std_logic_vector(4 downto 0);
        i_EX_regRd  : in std_logic_vector(4 downto 0);
        i_MEM_regRd : in std_logic_vector(4 downto 0);
        i_EX_regWr  : in std_logic;
        i_MEM_regWr : in std_logic;
        o_ForwardA  : out std_logic_vector(1 downto 0);
        o_ForwardB  : out std_logic_vector(1 downto 0));
    end component;


       constant CLK_PER: time := gCLK_HPER * 2;
       signal clk         : std_logic;
       signal rst         : std_logic;
       signal s_ID_regRs  : std_logic_vector(4 downto 0);
       signal s_ID_regRt  : std_logic_vector(4 downto 0);
       signal s_EX_regRd  : std_logic_vector(4 downto 0);
       signal s_MEM_regRd : std_logic_vector(4 downto 0);
       signal s_EX_regWr  : std_logic;
       signal s_MEM_regWr : std_logic;
       signal s_ForwardA  : std_logic_vector(1 downto 0);
       signal s_ForwardB  : std_logic_vector(1 downto 0);
begin
    DUT: hazardDetectionUnit
    port map(
       i_ID_regRs   => s_ID_regRs,
       i_ID_regRt   => s_ID_regRt,
       i_EX_regRd   => s_EX_regRd,
       i_MEM_regRd  => s_MEM_regRd,
       i_EX_regWr   => s_EX_regWr,
       i_MEM_regWr  => s_MEM_regWr,
       o_ForwardA   => s_ForwardA,
       o_ForwardB   => s_ForwardB);

    clkProcess: process begin
        clk <= '0';
        wait for gCLK_HPER;
        clk <= '1';
        wait for gCLK_HPER;
    end process;


    TB:process begin

	rst <= '1';
	wait for CLK_PER;
	rst <= '0';
	wait for CLK_PER;

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "10000";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "10000";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '1';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 10
    --ForwardB = 00

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "10001";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '1';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "10000";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "10000";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '1';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 10

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "10001";
    s_MEM_regRd <= "00000";
    s_EX_regWr  <= '1';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '1';
	wait for CLK_PER;
    --ForwardA = 01
    --ForwardB = 00

    s_ID_regRs  <= "10000";
    s_ID_regRt  <= "00000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10001";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '1';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '0';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10000";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '1';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 01

    s_ID_regRs  <= "00000";
    s_ID_regRt  <= "10000";
    s_EX_regRd  <= "00000";
    s_MEM_regRd <= "10001";
    s_EX_regWr  <= '0';
    s_MEM_regWr <= '1';
	wait for CLK_PER;
    --ForwardA = 00
    --ForwardB = 00

    



    end process;

end architecture;
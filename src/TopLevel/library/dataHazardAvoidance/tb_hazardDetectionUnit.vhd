library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_hazardDetectionUnit is
    generic(gCLK_HPER : time := 10 ns);
end tb_hazardDetectionUnit;

architecture structural of tb_hazardDetectionUnit is
  
    component hazardDetectionUnit is
        port (i_IF_regRs    : in std_logic_vector(4 downto 0);
        i_IF_regRt    : in std_logic_vector(4 downto 0);
        i_ID_regRt    : in std_logic_vector(4 downto 0);
        i_ID_memRead  : in std_logic;
        o_PCWrite     : out std_logic;
        o_IFWrite     : out std_logic;
        o_controlMUX  : out std_logic); --o_stall :  out std_logic ?
    end component;


       constant CLK_PER: time := gCLK_HPER * 2;
       signal clk          : std_logic;
       signal rst          : std_logic;
       signal s_IF_regRs   : std_logic_vector(4 downto 0);
       signal s_IF_regRt   : std_logic_vector(4 downto 0);
       signal s_ID_regRd   : std_logic_vector(4 downto 0);
       signal s_ID_memRead : std_logic;
       signal s_PCWrite    : std_logic_vector(1 downto 0);
       signal s_IFWrite    : std_logic_vector(1 downto 0);
       signal s_controlMUX : std_logic;
     --signal s_stall      : std_logic;
begin
    DUT: hazardDetectionUnit
    port map(
       i_IF_regRs   => s_IF_regRs,
       i_IF_regRt   => s_IF_regRt,
       i_ID_regRd   => s_ID_regRd,
       i_ID_regRd   => s_ID_regRd,
       o_PCWrite    => s_PCWrite,
       o_IFWrite    => s_IFWrite,
       o_controlMUX  => s_controlMUX); --o_stall => s_stall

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

    i_IF_regRs   => "10000",
    i_IF_regRt   => "00000",
    i_ID_regRd   => "10000",
    i_ID_regRd   => "00000",
	wait for CLK_PER;
    --s_PCWrite =
    --s_IFWrite = 
    --s_controlMUX =



    end process;

end architecture;
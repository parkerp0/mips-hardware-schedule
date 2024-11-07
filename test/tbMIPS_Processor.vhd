library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tbMIPS_Processor is
    generic(gCLK_HPER : time := 1 ns);
end tbMIPS_Processor;

architecture structural of tbMIPS_Processor is
  
    component MIPS_Processor is
    port(
       iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(31 downto 0);
       iInstExt        : in std_logic_vector(31 downto 0);
       oALUOut         : out std_logic_vector(31 downto 0));
    end component;


    constant CLK_PER: time := gCLK_HPER * 2;
       signal clk        : std_logic;
       signal rst        : std_logic;
       signal iInstLd    : std_logic;
       signal iInstAddr  : std_logic_vector(31 downto 0);
       signal iInstExt   : std_logic_vector(31 downto 0);
       signal oALUOut    : std_logic_vector(31 downto 0);
begin
    DUT: MIPS_Processor
    port map(
       iCLK            => clk,
       iRST            => rst,
       iInstLd         => iInstLd,
       iInstAddr       => iInstAddr,
       iInstExt        => iInstExt,
       oALUOut         => oALUOut);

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

	iInstLd <= '1';
	iInstAddr <= x"00000000";
	iInstExt <= "00100101000010010000000000000001";
	wait for CLK_PER;

	iInstAddr <= x"00000004";
	iInstExt <= "00100101001010100000000000000010";
	wait for CLK_PER;


    end process;

end architecture;
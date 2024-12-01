library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_hazardDetectionUnit is
    generic(gCLK_HPER : time := 10 ns);
end tb_hazardDetectionUnit;

architecture structural of tb_hazardDetectionUnit is
  
    component hazardDetectionUnit is
        port (i_ID_regRs    : in std_logic_vector(4 downto 0);
              i_ID_regRt    : in std_logic_vector(4 downto 0);
              i_EX_regRt    : in std_logic_vector(4 downto 0);
              i_EX_memRead  : in std_logic;
              o_PCWrite     : out std_logic;
              o_IFWrite     : out std_logic;
              o_stall       : out std_logic);
    end component;


       constant CLK_PER: time := gCLK_HPER * 2;
       signal s_ID_regRs : std_logic_vector(4 downto 0);
       signal s_ID_regRt : std_logic_vector(4 downto 0);
       signal s_EX_regRt : std_logic_vector(4 downto 0);
       signal s_EX_memRead : std_logic;
       signal s_PCWrite : std_logic;
       signal s_IFWrite : std_logic;
       signal s_stall : std_logic;
       
begin
    DUT: hazardDetectionUnit
    port map(
        i_ID_regRs => s_ID_regRs,
        i_ID_regRt => s_ID_regRt,
        i_EX_regRt => s_EX_regRt,
        i_EX_memRead => s_EX_memRead,
        o_PCWrite => s_PCWrite,
        o_IFWrite => s_IFWrite,
        o_stall => s_stall); 

    TB:process begin

    s_ID_regRs   <= "10000";
    s_ID_regRt   <= "00000";
    s_EX_regRt   <= "10000";
    s_EX_memRead <= '0';
	wait for CLK_PER;

    s_ID_regRs   <= "10000";
    s_ID_regRt   <= "00000";
    s_EX_regRt   <= "10000";
    s_EX_memRead <= '1';
    wait for CLK_PER;

    end process;

end architecture;
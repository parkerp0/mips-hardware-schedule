library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all; 

entity hazardDetectionUnit is
    port (i_IF_regRs    : in std_logic_vector(4 downto 0);
          i_IF_regRt    : in std_logic_vector(4 downto 0);
          i_ID_regRt    : in std_logic_vector(4 downto 0);
          i_ID_memRead  : in std_logic;
          o_PCWrite     : out std_logic;
          o_IFWrite     : out std_logic;
          o_controlMUX  : out std_logic); --o_stall :  out std_logic ?
end hazardDetectionUnit;

architecture behavioral of hazardDetectionUnit is

begin

    process(i_IF_regRs, i_IF_regRt, i_ID_regRt i_ID_memRead)
    begin           
    
  --o_stall      <= '0';
    o_PCWrite    <= '1';
    o_IFWrite    <= '1';
    o_controlMUX <= '1';

    if (i_ID_memRead = '1') and ((i_ID_regRt = i_IF_regRs) or (i_ID_regRt = i_IF_regRt)) 
      --o_stall     <= '1';
        o_PCWrite    <= '0';
        o_IFWrite    <= '0';
        o_controlMUX <= '0';
    end if;

    end process;
end behavioral;
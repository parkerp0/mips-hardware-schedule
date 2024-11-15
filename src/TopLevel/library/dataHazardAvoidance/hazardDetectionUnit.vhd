library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all; 

entity hazardDetectionUnit is
    port (i_ID_regRs    : in std_logic_vector(4 downto 0);
          i_ID_regRt    : in std_logic_vector(4 downto 0);
          i_EX_regRt    : in std_logic_vector(4 downto 0);
          i_EX_memRead  : in std_logic;
          i_EX_takeControl: in std_logic;
          o_PCWrite     : out std_logic;
          o_IFWrite     : out std_logic;
          o_EXWrite     :  out std_logic;
          o_flush       : out std_logic); 
end hazardDetectionUnit;

architecture behavioral of hazardDetectionUnit is

begin

  o_flush <= i_EX_takeControl;

    process(i_ID_regRs, i_ID_regRt, i_EX_regRt, i_EX_memRead,i_EX_takeControl)
    begin           
    
    if(i_EX_takeControl = '1') then
        o_IFWrite <= '0';
    else 
        o_IFWrite    <= '1';
    end if;

    if (i_EX_memRead = '1') and ((i_EX_regRt = i_ID_regRs) or (i_EX_regRt = i_ID_regRt)) then
        o_PCWrite    <= '0';
        o_EXWrite      <= '0';
    else 
        o_EXWrite      <= '1';
        o_PCWrite    <= '1';
    end if;

    end process;
end behavioral;
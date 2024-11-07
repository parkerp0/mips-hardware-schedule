library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all; 

entity forwardingUnit is
    port (i_ID_regRs  : in std_logic_vector(4 downto 0);
          i_ID_regRt  : in std_logic_vector(4 downto 0);
          i_EX_regRd  : in std_logic_vector(4 downto 0);
          i_MEM_regRd : in std_logic_vector(4 downto 0);
          i_EX_regWr  : in std_logic;
          i_MEM_regWr : in std_logic;
          o_ForwardA  : out std_logic_vector(1 downto 0);
          o_ForwardB  : out std_logic_vector(1 downto 0));
end forwardingUnit;

architecture behavioral of forwardingUnit is

begin

    process(i_EX_regWr, i_EX_regRd, i_ID_regRs, i_ID_regRt, i_MEM_regWr, i_MEM_regRd)
    begin
        --EX Hazard
            --Rs
    if (i_EX_regWr = '1') and (i_EX_regRd /= "00000") and (i_EX_regRd = i_ID_regRs) then
        o_ForwardA <= "10";
    end if;

            --Rt
    if (i_EX_regWr = '1') and (i_EX_regRd /= "00000") and (i_EX_regRd = i_ID_regRt) then
        o_ForwardB <= "10";
    end if;

        --MEM Hazard
            --Rs 
    if (i_MEM_regWr = '1') and (i_MEM_regRd /= "00000") and not((i_EX_regWr = '1') and (i_EX_regRd /= "00000")
        and (i_EX_regRd = i_ID_regRs)) and (i_MEM_regRd = i_ID_regRs) then
        o_ForwardA <= "01";
    end if;

            --Rt
    if (i_MEM_regWr = '1') and (i_MEM_regRd /= "00000") and not((i_EX_regWr = '1') and (i_EX_regRd /= "00000")
        and (i_EX_regRd = i_ID_regRt)) and (i_MEM_regRd = i_ID_regRt) then
        o_ForwardB <= "01";
    end if;

    end process;
end behavioral;
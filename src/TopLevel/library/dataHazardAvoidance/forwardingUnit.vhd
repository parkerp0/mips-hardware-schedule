library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all; 

entity forwardingUnit is
    port (i_EX_aluSrc : in std_logic;
          i_EX_regRs  : in std_logic_vector(4 downto 0);
          i_EX_regRt  : in std_logic_vector(4 downto 0);
          i_MEM_regRd  : in std_logic_vector(4 downto 0);
          i_WB_regRd : in std_logic_vector(4 downto 0);
          i_MEM_regWr  : in std_logic;
          i_WB_regWr : in std_logic;
          o_ForwardA  : out std_logic_vector(1 downto 0);
          o_ForwardB  : out std_logic_vector(1 downto 0);
          o_ForwardC  : out std_logic_vector(1 downto 0));
end forwardingUnit;

architecture behavioral of forwardingUnit is


begin

    process(i_MEM_regWr, i_MEM_regRd, i_EX_regRs, i_EX_regRt, i_WB_regWr, i_WB_regRd, i_EX_aluSrc)
    begin           

    --Rs
        --No Hazard
    o_ForwardA <= "00";
        --MEM Hazard
    if (i_MEM_regWr = '1') and (i_MEM_regRd /= "00000") and (i_MEM_regRd = i_EX_regRs) then
        o_ForwardA <= "10";
        --WB Hazard
    elsif (i_WB_regWr = '1') and (i_WB_regRd /= "00000") and not((i_MEM_regWr = '1') and (i_MEM_regRd /= "00000")
        and (i_MEM_regRd = i_EX_regRs)) and (i_WB_regRd = i_EX_regRs) then
        o_ForwardA <= "01";
    end if;

    --Rt
        --No Hazard
    o_ForwardB <= "00";
    if (i_EX_aluSrc = '1') then
        o_ForwardB <= "11";
        --MEM Hazard
    elsif (i_MEM_regWr = '1') and (i_MEM_regRd /= "00000") and (i_MEM_regRd = i_EX_regRt) then
        o_ForwardB <= "10";
         --WB Hazard
    elsif (i_WB_regWr = '1') and (i_WB_regRd /= "00000") and not((i_MEM_regWr = '1') and (i_MEM_regRd /= "00000")
        and (i_MEM_regRd = i_EX_regRt)) and (i_WB_regRd = i_EX_regRt) then
        o_ForwardB <= "01";
    end if;

        --Select correct data for data memory if there is hazards
        --No Hazard
    o_ForwardC <= "00";
        --MEM Hazard
    if (i_MEM_regWr = '1') and (i_MEM_regRd /= "00000") and (i_MEM_regRd = i_EX_regRt) then
        o_ForwardC <= "10";
         --WB Hazard
    elsif (i_WB_regWr = '1') and (i_WB_regRd /= "00000") and not((i_MEM_regWr = '1') and (i_MEM_regRd /= "00000")
        and (i_MEM_regRd = i_EX_regRt)) and (i_WB_regRd = i_EX_regRt) then
        o_ForwardC <= "01";
    end if;

    end process;
end behavioral;
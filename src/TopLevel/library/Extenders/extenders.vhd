-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- Extenders.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of my first MIPS
-- datapath including a register file and the adder-subtractor.
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity extenders is
  port(i_s_z    : in  std_logic;
       i_imm    : in  std_logic_vector(15 downto 0);                        
       o_exten  : out std_logic_vector(31 downto 0));
end extenders;

architecture behavioral of extenders is


  
begin

    process(i_s_z, i_imm)
	begin
	if i_s_z = '0' then
		if i_imm(15) ='1' then
			o_exten <= "1111111111111111" & i_imm;
		else 
			o_exten <= "0000000000000000" & i_imm;
		end if;
	else 
		o_exten <= "0000000000000000" & i_imm;
	end if;
    end process;



end behavioral;
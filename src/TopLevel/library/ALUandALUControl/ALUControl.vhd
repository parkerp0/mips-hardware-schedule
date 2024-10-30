-- Will Roepsch
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- ALUControl.vhd
-------------------------------------------------------------------------
-- DESCRIPTION:This file is used to intagrate our 6 bits from instruction file and the 4 bits from contrl(opcode) to tell the 
-- ALU what tasks to perform
--
-- NOTE
-- 10/13/24 by Will Roepsch:.
-------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity ALUControl is
	port(
		i_aluControl	:in std_logic_vector(3 downto 0);	--opcode
		i_function	:in std_logic_vector(5 downto 0);	--function
		o_aluBus	:out std_logic_vector(3 downto 0));

	end entity ALUControl;
--------------------------------------------------------------------------------------
--to make this easier to inturperat since we dont want 10 bits going into the ALU for control I made a key
-- 
--		For all R-Fromat inst. i.e. ALUop(i_aluControl)= '0000' we will return ---- for the output(o_aluBus)
--      ________________________________
--	|add	| 0000 |addu	| 0001 |
--	|sub	| 0010 |subu	| 0011 |
--	|slt	| 0100 |sll		| 0101 |
--	|sra	| 0110 |srl		| 0111 |
--	|or		| 1000 |and		| 1001 |
--	|nor	| 1010 |xor		| 1011 |
--	|	    | 1100 |		| 1101 |
--  |		| 1110 |		| 1111 |
--      ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

architecture Behave of ALUControl is
begin
	process(i_aluControl, i_function)
	begin
		if (i_aluControl = "0000") then  -- R-format instructions
			case i_function is
				when "100000" => o_aluBus <= "0000"; -- add
				when "100001" => o_aluBus <= "0001"; -- addu
				when "100010" => o_aluBus <= "0010"; -- sub
				when "100011" => o_aluBus <= "0011"; -- subu
				when "101010" => o_aluBus <= "0100"; -- slt
				when "100100" => o_aluBus <= "1001"; -- and
				when "100101" => o_aluBus <= "1000"; -- or
				when "100110" => o_aluBus <= "1011"; -- xor
				when "100111" => o_aluBus <= "1010"; -- nor
				when "000000" => o_aluBus <= "0101"; -- sll
				when "000010" => o_aluBus <= "0111"; -- srl
				when "000011" => o_aluBus <= "0110"; -- sra
				when others   => o_aluBus <= "1111"; -- undefined
				report "This is not a valid code for the ALU" severity error;
			end case;
		else  -- For other instruction types, pass through i_aluControl(opcode)
			case i_alucontrol is
				when "1000" => o_aluBus <= "0000"; -- addi is the same as add
				when "1001" => o_aluBus <= "0001"; -- addiu is the same as addu
				when "1100" => o_aluBus <= "1001"; -- andi
				when "1101" => o_aluBus <= "1000"; -- ori is the same as add
				when "0100" => o_aluBus <= "0010"; -- beq
				when "0101" => o_aluBus <= "0010"; -- bne			
				when "1010" => o_aluBus <= "0100"; --slti
				when "1110" => o_aluBus <= "1011"; --xori
				when "1111" => o_aluBus <= "0101"; --lui
				when "0011" => o_aluBus <= "0000"; --lw --same config for jal but no dup
				when "1011" => o_aluBus <= "0000"; --sw
				when "0010" => o_aluBus <= "0000"; --j
				when others   => o_aluBus <= "1111"; -- undefined
				report "Not on list for commands in ALU" severity error;
			end case;
			--o_aluBus <= i_aluControl;
		end if;
	end process;
end architecture behave;


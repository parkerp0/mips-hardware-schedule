-- Will Roepsch
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- PartialFullAdder.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This should be a partial adder minus the second
-- and and the or gate for the carry bit-- THIS HAS BEEN CHANGED TO A FULL ADDER JUST DIDNT CHANGE NAME TO NOT CLUTTER WORK FILE. 
-- NOTE
-- 10/13/24 by Will Roepsch:.
-------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity PartialFullAdder is
  port (
    i_bit1  : in  std_logic;
    i_bit2  : in  std_logic;
    i_carry : in  std_logic;
    o_sum   : out std_logic;
    o_carry : out std_logic
  );
end PartialFullAdder;

architecture behavior of PartialFullAdder is
begin
  process(i_bit1, i_bit2, i_carry)
  begin
    -- Full Adder logic: Sum and Carry
    o_sum   <= (i_bit1 xor i_bit2) xor i_carry; -- Sum
    o_carry <= (i_bit1 and i_bit2) or (i_carry and (i_bit1 xor i_bit2)); -- Carry
  end process;
end behavior;

-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- org4.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 4-input 
-- OR gate.
--
--
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity org4 is
    Port  (i_A, i_B, i_C, i_D : in  std_logic;
		          o_F : out std_logic);
end org4;

architecture structure of org4 is

  component org2
    port(i_A          : in  std_logic;
         i_B          : in  std_logic;
         o_F          : out std_logic);  
  end component;

  signal o1_out, o2_out	      : std_logic;

begin

  ---------------------------------------------------------------------------
  -- Level 0
  ---------------------------------------------------------------------------

  o1: org2  port MAP (i_A => i_A,
                      i_B => i_B,
                      o_F => o1_out);

  o2: org2  port MAP (i_A => i_C,
                      i_B => i_D,
                      o_F => o2_out);

  --------------------------------------------------------------------------
  -- Level 1
  --------------------------------------------------------------------------

  o3: org2  port MAP (i_A => o1_out,
                      i_B => o2_out,
                      o_F => o_F);


end structure; 
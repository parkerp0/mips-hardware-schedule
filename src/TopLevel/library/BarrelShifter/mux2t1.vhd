-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- mux2t1.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 2-input 
-- multiplexer.
--
--
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity mux2t1 is
    Port  (i_D0, i_D1, i_S : in  std_logic;
		       o_O : out std_logic);
end mux2t1;

architecture structure of mux2t1 is
  -- Describe the component entities as defined in invg.vhd, andg2.vhd,
  -- org2.vhd.
  component invg
    port(i_A          : in  std_logic;
         o_F          : out std_logic);
  end component; 

  component andg2
    port(i_A          : in  std_logic;
         i_B          : in  std_logic;
         o_F          : out std_logic);
  end component;

  component org2
    port(i_A          : in  std_logic;
         i_B          : in  std_logic;
         o_F          : out std_logic);  
  end component;

  --Signals to carry and values
  signal p1_out, p2_out	      : std_logic;
  --Signal to carry i_S not
  signal i_Sn                 : std_logic;

begin

  ---------------------------------------------------------------------------
  -- Level 0: Invert i_S
  ---------------------------------------------------------------------------

  n1: invg  port MAP (i_A => i_S,
                      o_F => i_Sn);

  --------------------------------------------------------------------------
  -- Level 1: And i_D0 AND i_Sn and i_D1 AND i_S 
  --------------------------------------------------------------------------

  a1: andg2 port MAP (i_A => i_D0,
		      i_B => i_Sn,
                      o_F => p1_out);

  a2: andg2 port MAP (i_A => i_D1,
                      i_B => i_S,
                      o_F => p2_out);

  --------------------------------------------------------------------------
  -- Level 2: OR the output of the two AND's
  --------------------------------------------------------------------------

  o1: org2  port MAP (i_A => p1_out,
		      i_B => p2_out,
		      o_F => o_O);

end structure; 

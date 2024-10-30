-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- mux8t1.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of an 8-input 
-- multiplexer with structural VHDL.
--
--
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity mux8t1 is
    Port  (i_D0, i_D1, i_D2, i_D3, i_D4, i_D5, i_D6, i_D7,
                       i_S0, i_S1, i_S2,
                       i_En : in std_logic;
		       o_O : out std_logic);
end mux8t1;

architecture structure of mux8t1 is

  component mux2t1
    port(i_D0, i_D1, i_S : in  std_logic;
		     o_O : out std_logic);
  end component; 

  signal m1_out, m2_out, m3_out, m4_out, m5_out, m6_out, m7_out: std_logic;

begin

  ---------------------------------------------------------------------------
  -- Level 0: No. of MUX = 8/2 = 4
  ---------------------------------------------------------------------------

  mux1: mux2t1  port MAP (i_D0 => i_D0,
                          i_D1 => i_D1,
                          i_S => i_S0,
                          o_O => m1_out);

  mux2: mux2t1  port MAP (i_D0 => i_D2,
                          i_D1 => i_D3,
                          i_S => i_S0,
                          o_O => m2_out);

  mux3: mux2t1  port MAP (i_D0 => i_D4,
                          i_D1 => i_D5,
                          i_S => i_S0,
                          o_O => m3_out);

  mux4: mux2t1  port MAP (i_D0 => i_D6,
                          i_D1 => i_D7,
                          i_S => i_S0,
                          o_O => m4_out);

  --------------------------------------------------------------------------
  -- Level 1: No. of MUX = 4/2 = 2
  --------------------------------------------------------------------------

  mux5: mux2t1 port MAP (i_D0 => m1_out,
		         i_D1 => m2_out,
                         i_S => i_S1,
                         o_O => m5_out);

  mux6: mux2t1 port MAP (i_D0 => m3_out,
		         i_D1 => m4_out,
                         i_S => i_S1,
                         o_O => m6_out);

  --------------------------------------------------------------------------
  -- Level 2: No. of MUX = 2/2 = 1
  --------------------------------------------------------------------------

  mux7: mux2t1 port MAP (i_D0 => m5_out,
		         i_D1 => m6_out,
                         i_S => i_S2,
                         o_O => m7_out);

  mux8: mux2t1 port MAP (i_D0 => '0' ,
		         i_D1 => m7_out,
                         i_S => i_En,
                         o_O => o_O);


end structure; 
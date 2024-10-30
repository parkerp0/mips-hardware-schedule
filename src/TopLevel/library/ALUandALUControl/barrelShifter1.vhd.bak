-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- barrelShifter.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a barrel shifter
-- that supports arithmetic, logical, right, and left shifting operations
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity barrelShifter1 is
  generic (N : integer := 32);
  port(i_D       : in std_logic_vector(N-1 downto 0);   -- Data input
       i_SH      : in std_logic_vector(4 downto 0);     -- Shift amount, "01001" shifts by 9
       i_dir     : in std_logic;                        -- 0 is right, 1 is left
       i_type    : in std_logic;                        -- 0 is logical, 1 is arithmetic
       o_Q       : out std_logic_vector(N-1 downto 0)); 
end barrelShifter1;

architecture structural of barrelShifter1 is

  component mux2t1
    port(i_S          : in std_logic;
         i_D0         : in std_logic;
         i_D1         : in std_logic;
         o_O          : out std_logic);
   end component;

  component invg
    port(i_A          : in std_logic;
         o_F          : out std_logic);
  end component; 

  signal mux0_out : std_logic_vector(N-1 downto 0);
  signal mux1_out : std_logic_vector(N-1 downto 0);
  signal mux2_out : std_logic_vector(N-1 downto 0);
  signal mux3_out : std_logic_vector(N-1 downto 0);
  signal mux4_out : std_logic_vector(N-1 downto 0);
  signal shtype : std_logic;
  signal data : std_logic_vector(N-1 downto 0);
  
begin

  process (i_type, i_D)
  begin
    if i_type = '1' then
      if i_D(31) = '1' then
        shtype <= '1';
      else 
        shtype <= '0';
      end if;
    else 
      shtype <= '0';
    end if;
  end process;


  rev1: for i in 0 to 31 generate
    data(i) <= i_D(i) when i_dir='0' else i_D(31 - i);
  end generate;

 --First stage 

  mux0a: mux2t1 port MAP (i_S    => i_SH(0), 
			  i_D0   => data(31), 
			  i_D1   => shtype,
                      	  o_O    => mux0_out(31));

  
  MUX0B: for i in 30 downto 0 generate
    mux0b: mux2t1 port MAP (i_S    => i_SH(0), 
			    i_D0   => data(i), 
			    i_D1   => data(i+1),
                      	    o_O    => mux0_out(i));
  end generate MUX0B;

 --Second stage 

  MUX1A: for i in 31 downto 30 generate
    mux1a: mux2t1 port MAP (i_S    => i_SH(1), 
			    i_D0   => mux0_out(i), 
			    i_D1   => shtype,
                      	    o_O    => mux1_out(i));
  end generate MUX1A;

  MUX1B: for i in 29 downto 0 generate
    mux1b: mux2t1 port MAP (i_S    => i_SH(1), 
			    i_D0   => mux0_out(i), 
			    i_D1   => mux0_out(i+2),
                      	    o_O    => mux1_out(i));
  end generate MUX1B;

--Third stage

  MUX2A: for i in 31 downto 28 generate
    mux2a: mux2t1 port MAP (i_S    => i_SH(2), 
			    i_D0   => mux1_out(i), 
			    i_D1   => shtype,
                      	    o_O    => mux2_out(i));
  end generate MUX2A;

  MUX2B: for i in 27 downto 0 generate
    mux2b: mux2t1 port MAP (i_S    => i_SH(2), 
			    i_D0   => mux1_out(i), 
			    i_D1   => mux1_out(i+4),
                      	    o_O    => mux2_out(i));
  end generate MUX2B;

--Fourth stage

  MUX3A: for i in 31 downto 24 generate
    mux3a: mux2t1 port MAP (i_S    => i_SH(3), 
			    i_D0   => mux2_out(i), 
			    i_D1   => shtype,
                      	    o_O    => mux3_out(i));
  end generate MUX3A;

  MUX3B: for i in 23 downto 0 generate
    mux3b: mux2t1 port MAP (i_S    => i_SH(3), 
			    i_D0   => mux2_out(i), 
			    i_D1   => mux2_out(i+8),
                      	    o_O    => mux3_out(i));
  end generate MUX3B;

--Fifth stage

  MUX4A: for i in 31 downto 16 generate
    mux4a: mux2t1 port MAP (i_S    => i_SH(4), 
			    i_D0   => mux3_out(i), 
			    i_D1   => shtype,
                      	    o_O    => mux4_out(i));
  end generate MUX4A;

  MUX4B: for i in 15 downto 0 generate
    mux4b: mux2t1 port MAP (i_S    => i_SH(4), 
			    i_D0   => mux3_out(i), 
			    i_D1   => mux3_out(i+16),
                      	    o_O    => mux4_out(i));
  end generate MUX4B;

  rev2: for i in 0 to 31 generate
    o_Q(i) <= mux4_out(i) when i_dir='0' else mux4_out(31 - i);
  end generate;

end structural;
-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_dec5t32.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the 5-32 decoder unit
-- using dataflow VHDL.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;  -- For logic types I/O
library std;
use std.env.all;                -- For hierarchical/external signals
use std.textio.all;             -- For basic I/O

-- Usually name your testbench similar to below for clarity tb_<name>
-- TODO: change all instances of tb_mux2t1 to reflect the new testbench.
entity tb_dec5t32 is
  generic(gCLK_HPER   : time := 10 ns);   -- Generic for half of the clock cycle period
end tb_dec5t32;

architecture mixed of tb_dec5t32 is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component dec5t32 is
  port(i_W : in  std_logic_vector(4 downto 0);
       o_Y : out std_logic_vector(31 downto 0));
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK, reset : std_logic := '0';

-- TODO: change input and output signals as needed.
signal s_i_W  : std_logic_vector(4 downto 0);
signal s_o_Y  : std_logic_vector(31 downto 0);

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: dec5t32
  port map(
            i_W     => s_i_W,
            o_Y     => s_o_Y);
  --You can also do the above port map in one line using the below format: http://www.ics.uci.edu/~jmoorkan/vhdlref/compinst.html

  
  --This first process is to setup the clock for the test bench
  P_CLK: process
  begin
    CLK <= '1';         -- clock starts at 1
    wait for gCLK_HPER; -- after half a cycle
    CLK <= '0';         -- clock becomes a 0 (negative edge)
    wait for gCLK_HPER; -- after half a cycle, process begins evaluation again
  end process;

  -- Assign inputs for each test case.
  -- TODO: add test cases as needed.
  P_TEST_CASES: process
  begin
    wait for gCLK_HPER/2; -- for waveform clarity, I prefer not to change inputs on clk edges

    -- Test case 1:
    s_i_W   <= "00000";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000000001 
    -- Test case 2:
    s_i_W   <= "00001";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000000010 
    -- Test case 3:
    s_i_W   <= "00010";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000000100 
    -- Test case 4:
    s_i_W   <= "00011";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000001000 
    -- Test case 5:
    s_i_W   <= "00100";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000010000 
    -- Test case 6:
    s_i_W   <= "00101";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000000100000 
    -- Test case 7:
    s_i_W   <= "00110";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000001000000 
    -- Test case 8:
    s_i_W   <= "00111";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000010000000 
    -- Test case 9:
    s_i_W   <= "01000";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000000100000000 
    -- Test case 10:
    s_i_W   <= "01001";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000001000000000
    -- Test case 11:
    s_i_W   <= "01010";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000010000000000 
    -- Test case 12:
    s_i_W   <= "01011";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000000100000000000 
    -- Test case 13:
    s_i_W   <= "01100";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000001000000000000 
    -- Test case 14:
    s_i_W   <= "01101";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000010000000000000 
    -- Test case 15:
    s_i_W   <= "01110";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000000100000000000000 
    -- Test case 16:
    s_i_W   <= "01111";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000001000000000000000 
    -- Test case 17:
    s_i_W   <= "10000";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000010000000000000000 
    -- Test case 18:
    s_i_W   <= "10001";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000000100000000000000000 
    -- Test case 19:
    s_i_W   <= "10010";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000001000000000000000000 
    -- Test case 20:
    s_i_W   <= "10011";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000010000000000000000000 
    -- Test case 21:
    s_i_W   <= "10100";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000000100000000000000000000 
    -- Test case 22:
    s_i_W   <= "10101";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000001000000000000000000000 
    -- Test case 23:
    s_i_W   <= "10110";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000010000000000000000000000 
    -- Test case 24:
    s_i_W   <= "10111";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000000100000000000000000000000 
    -- Test case 25:
    s_i_W   <= "11000";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000001000000000000000000000000 
    -- Test case 26:
    s_i_W   <= "11001";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000010000000000000000000000000 
    -- Test case 27:
    s_i_W   <= "11010";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00000100000000000000000000000000 
    -- Test case 28:
    s_i_W   <= "11011";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00001000000000000000000000000000 
    -- Test case 29:
    s_i_W   <= "11100";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00010000000000000000000000000000 
    -- Test case 30:
    s_i_W   <= "11101";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 00100000000000000000000000000000 
    -- Test case 31:
    s_i_W   <= "11110";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 01000000000000000000000000000000 
    -- Test case 32:
    s_i_W   <= "11111";  
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 10000000000000000000000000000000 



  end process;

end mixed;
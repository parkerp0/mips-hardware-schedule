-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_mux8t1.vhd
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
entity tb_mux8t1 is
  generic(gCLK_HPER   : time := 10 ns);   -- Generic for half of the clock cycle period
end tb_mux8t1;

architecture mixed of tb_mux8t1 is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component mux8t1 is
  port(i_D0, i_D1, i_D2, i_D3, i_D4, i_D5, i_D6, i_D7,
       i_S0, i_S1, i_S2,
       i_En : in std_logic;
       o_O : out std_logic);
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK, reset : std_logic := '0';

-- TODO: change input and output signals as needed.
signal s_i_D0  : std_logic;
signal s_i_D1  : std_logic;
signal s_i_D2  : std_logic;
signal s_i_D3  : std_logic;
signal s_i_D4  : std_logic;
signal s_i_D5  : std_logic;
signal s_i_D6  : std_logic;
signal s_i_D7  : std_logic;
signal s_i_S0  : std_logic;
signal s_i_S1  : std_logic;
signal s_i_S2  : std_logic;
signal s_i_En  : std_logic;
signal s_o_O  : std_logic;

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: mux8t1
  port map(
            i_D0     => s_i_D0,
            i_D1     => s_i_D1,
            i_D2     => s_i_D2,
            i_D3     => s_i_D3,
            i_D4     => s_i_D4,
            i_D5     => s_i_D5,
            i_D6     => s_i_D6,
            i_D7     => s_i_D7,
            i_S0     => s_i_S0,
            i_S1     => s_i_S1,
            i_S2     => s_i_S2,
            i_En     => s_i_En,
            o_O     => s_o_O);
  --You can also do the above port map in one line using the below format: http://www.ics.uci.edu/~jmoorkan/vhdlref/compinst.html

  
  --This first process is to setup the clock for the test bench
  P_CLK: process
  begin
    CLK <= '1';         -- clock starts at 1
    wait for gCLK_HPER; -- after half a cycle
    CLK <= '0';         -- clock becomes a 0 (negative edge)
    wait for gCLK_HPER; -- after half a cycle, process begins evaluation again
  end process;

  P_RST: process
  begin
  	reset <= '0';   
    wait for gCLK_HPER/2;
	reset <= '1';
    wait for gCLK_HPER*2;
	reset <= '0';
	wait;
  end process;  

  -- Assign inputs for each test case.
  -- TODO: add test cases as needed.
  P_TEST_CASES: process
  begin
    wait for gCLK_HPER/2; -- for waveform clarity, I prefer not to change inputs on clk edges

    -- Test case 1:
    s_i_D0   <= '0';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';   
    s_i_S0   <= '0';
    s_i_S1   <= '0';
    s_i_S2   <= '0';
    s_i_En   <= '0';
    wait for gCLK_HPER*2;
    -- Expect: o_O is 0.
    -- Test case 2:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '1';
    s_i_S1   <= '0';
    s_i_S2   <= '0';
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 3:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '0';
    s_i_S1   <= '1';
    s_i_S2   <= '0';  
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 4:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '0';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '1';
    s_i_S1   <= '1';
    s_i_S2   <= '0';
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 5:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '0';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '0';
    s_i_S1   <= '0';
    s_i_S2   <= '1';
    s_i_En   <= '1';    
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 6:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '0';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '1';
    s_i_S1   <= '0';
    s_i_S2   <= '1'; 
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 7:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '0';  
    s_i_D7   <= '1';  
    s_i_S0   <= '0';
    s_i_S1   <= '1';
    s_i_S2   <= '1';  
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 8:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '0';  
    s_i_S0   <= '1';
    s_i_S1   <= '1';
    s_i_S2   <= '1';  
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0. 
    -- Test case 9:
    s_i_D0   <= '0';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '0';   
    s_i_S0   <= '1';
    s_i_S1   <= '1';
    s_i_S2   <= '0';  
    s_i_En   <= '1';
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 1 
    -- Test case 10:
    s_i_D0   <= '1';  
    s_i_D1   <= '1';  
    s_i_D2   <= '1';  
    s_i_D3   <= '1';  
    s_i_D4   <= '1';  
    s_i_D5   <= '1';  
    s_i_D6   <= '1';  
    s_i_D7   <= '1';  
    s_i_S0   <= '1';
    s_i_S1   <= '0';
    s_i_S2   <= '1'; 
    s_i_En   <= '0'; 
    wait for gCLK_HPER*2;
    -- Expect: o_Y is 0


  end process;

end mixed;
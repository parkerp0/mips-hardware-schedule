-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_extenders.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for my first MIPS datapath.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;  -- For logic types I/O
library std;
use std.env.all;                -- For hierarchical/external signals
use std.textio.all;             -- For basic I/O

-- Usually name your testbench similar to below for clarity tb_<name>
-- TODO: change all instances of tb_mux2t1 to reflect the new testbench.
entity tb_extenders is
  generic(gCLK_HPER   : time := 50 ns);   -- Generic for half of the clock cycle period
end tb_extenders;

architecture mixed of tb_extenders is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component extenders is
	port 
	(i_s_z      : in  std_logic;
         i_imm      : in  std_logic_vector(15 downto 0);                        
         o_exten    : out std_logic_vector(31 downto 0));
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK : std_logic;

-- TODO: change input and output signals as needed.
signal s_s_z     : std_logic;
signal s_imm     : std_logic_vector(15 downto 0);
signal s_exten   : std_logic_vector(31 downto 0);

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: extenders
  port map( i_s_z     => s_s_z,
            i_imm     => s_imm,
            o_exten   => s_exten);

  
  --This first process is to setup the clock for the test bench
  P_CLK: process
  begin
    CLK <= '0';         -- clock starts at 0
    wait for gCLK_HPER; -- after half a cycle
    CLK <= '1';         -- clock becomes a 1 (pos edge)
    wait for gCLK_HPER; -- after half a cycle, process begins evaluation again
  end process;

  -- Assign inputs for each test case.
  -- TODO: add test cases as needed.
  P_TEST_CASES: process
  begin

    -- Test case for zero extension
    s_s_z <= '0';
    s_imm <= "0000000000000001"; -- Should result in 00000000000000010000000000000000
    wait for cCLK_PER;

    -- Test case for sign extension
    s_s_z <= '1';
    s_imm <= "1111111111111111"; -- Should result in 11111111111111111111111111111111
    wait for cCLK_PER;

    -- Test case for sign extension
    s_s_z <= '0';
    s_imm <= "1000000000000001"; -- Should result in 11111111111111111111111111111111
    wait for cCLK_PER;

    

       wait;
  end process;

end mixed;
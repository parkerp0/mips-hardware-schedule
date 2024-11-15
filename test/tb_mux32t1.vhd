-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_mux32t1.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the 32-1 mux.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;  -- For logic types I/O
library std;
use std.env.all;                -- For hierarchical/external signals
use std.textio.all;             -- For basic I/O

-- Usually name your testbench similar to below for clarity tb_<name>
-- TODO: change all instances of tb_mux2t1 to reflect the new testbench.
entity tb_mux32t1 is
  generic(gCLK_HPER   : time := 10 ns);   -- Generic for half of the clock cycle period
end tb_mux32t1;

architecture mixed of tb_mux32t1 is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component mux32t1 is
  port(i_D0, i_D1, i_D2, i_D3, i_D4, i_D5, i_D6, i_D7, i_D8, i_D9, i_D10, i_D11, i_D12, i_D13, i_D14, i_D15,
       i_D16, i_D17, i_D18, i_D19, i_D20, i_D21, i_D22, i_D23, i_D24, i_D25, i_D26, i_D27, i_D28, i_D29, i_D30, i_D31 : in std_logic_vector(31 downto 0);
       i_S : in std_logic_vector(4 downto 0);
       o_O : out std_logic_vector(31 downto 0));
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK, reset : std_logic := '0';

-- TODO: change input and output signals as needed.
signal s_i_D0  : std_logic_vector(31 downto 0);
signal s_i_D1  : std_logic_vector(31 downto 0);
signal s_i_D2  : std_logic_vector(31 downto 0);
signal s_i_D3  : std_logic_vector(31 downto 0);
signal s_i_D4  : std_logic_vector(31 downto 0);
signal s_i_D5  : std_logic_vector(31 downto 0);
signal s_i_D6  : std_logic_vector(31 downto 0);
signal s_i_D7  : std_logic_vector(31 downto 0);
signal s_i_D8  : std_logic_vector(31 downto 0);
signal s_i_D9  : std_logic_vector(31 downto 0);
signal s_i_D10  : std_logic_vector(31 downto 0);
signal s_i_D11  : std_logic_vector(31 downto 0);
signal s_i_D12  : std_logic_vector(31 downto 0);
signal s_i_D13  : std_logic_vector(31 downto 0);
signal s_i_D14  : std_logic_vector(31 downto 0);
signal s_i_D15  : std_logic_vector(31 downto 0);
signal s_i_D16  : std_logic_vector(31 downto 0);
signal s_i_D17  : std_logic_vector(31 downto 0);
signal s_i_D18  : std_logic_vector(31 downto 0);
signal s_i_D19  : std_logic_vector(31 downto 0);
signal s_i_D20  : std_logic_vector(31 downto 0);
signal s_i_D21  : std_logic_vector(31 downto 0);
signal s_i_D22  : std_logic_vector(31 downto 0);
signal s_i_D23  : std_logic_vector(31 downto 0);
signal s_i_D24  : std_logic_vector(31 downto 0);
signal s_i_D25  : std_logic_vector(31 downto 0);
signal s_i_D26  : std_logic_vector(31 downto 0);
signal s_i_D27  : std_logic_vector(31 downto 0);
signal s_i_D28  : std_logic_vector(31 downto 0);
signal s_i_D29  : std_logic_vector(31 downto 0);
signal s_i_D30  : std_logic_vector(31 downto 0);
signal s_i_D31  : std_logic_vector(31 downto 0);
signal s_i_S  : std_logic_vector(4 downto 0);
signal s_o_O  : std_logic_vector(31 downto 0);

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: mux32t1
  port map(
            i_D0     => s_i_D0,
            i_D1     => s_i_D1,
            i_D2     => s_i_D2,
            i_D3     => s_i_D3,
            i_D4     => s_i_D4,
            i_D5     => s_i_D5,
            i_D6     => s_i_D6,
            i_D7     => s_i_D7,
            i_D8     => s_i_D8,
            i_D9     => s_i_D9,
            i_D10    => s_i_D10,
            i_D11    => s_i_D11,
            i_D12    => s_i_D12,
            i_D13    => s_i_D13,
            i_D14    => s_i_D14,
            i_D15    => s_i_D15,
            i_D16    => s_i_D16,
            i_D17    => s_i_D17,
            i_D18    => s_i_D18,
            i_D19    => s_i_D19,
            i_D20    => s_i_D20,
            i_D21    => s_i_D21,
            i_D22    => s_i_D22,
            i_D23    => s_i_D23,
            i_D24    => s_i_D24,
            i_D25    => s_i_D25,
            i_D26    => s_i_D26,
            i_D27    => s_i_D27,
            i_D28    => s_i_D28,
            i_D29    => s_i_D29,
            i_D30    => s_i_D30,
            i_D31    => s_i_D31,
            i_S      => s_i_S,
            o_O      => s_o_O);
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
    s_i_D0   <= "00000000000000000000000000000001";  
    s_i_D1   <= "10101011010101010101010101010101";  
    s_i_D2   <= "10101011010101010101010101010101";  
    s_i_D3   <= "10101011010101010101010101010101";  
    s_i_D4   <= "10101011010101010101010101010101";  
    s_i_D5   <= "10101011010101010101010101010101";  
    s_i_D6   <= "10101011010101010101010101010101";  
    s_i_D7   <= "10101011010101010101010101010101";  
    s_i_D8   <= "10101011010101010101010101010101"; 
    s_i_D9   <= "10101011010101010101010101010101";  
    s_i_D10  <= "10101011010101010101010101010101"; 
    s_i_D11  <= "10101011010101010101010101010101";  
    s_i_D12  <= "10101011010101010101010101010101";  
    s_i_D13  <= "10101011010101010101010101010101";  
    s_i_D14  <= "10101011010101010101010101010101"; 
    s_i_D15  <= "10101011010101010101010101010101";  
    s_i_D16  <= "10101011010101010101010101010101";  
    s_i_D17  <= "10101011010101010101010101010101";  
    s_i_D18  <= "10101011010101010101010101010101";  
    s_i_D19  <= "10101011010101010101010101010101"; 
    s_i_D20  <= "10101011010101010101010101010101";  
    s_i_D21  <= "10101011010101010101010101010101";  
    s_i_D22  <= "10101011010101010101010101010101"; 
    s_i_D23  <= "10101011010101010101010101010101";  
    s_i_D24  <= "10101011010101010101010101010101";  
    s_i_D25  <= "10101011010101010101010101010101"; 
    s_i_D26  <= "10101011010101010101010101010101";  
    s_i_D27  <= "10101011010101010101010101010101";  
    s_i_D28  <= "10101011010101010101010101010101";  
    s_i_D29  <= "10101011010101010101010101010101";  
    s_i_D30  <= "10101011010101010101010101010101";  
    s_i_D31  <= "00000000000000000000000000000000";  
    s_i_S    <= "00000";
    wait for gCLK_HPER*2;

    -- Test case 2:
    s_i_D0   <= "10101011010101010101010101010101";  
    s_i_D1   <= "10101011010101010101010101010101";  
    s_i_D2   <= "10101011010101010101010101010101";  
    s_i_D3   <= "10101011010101010101010101010101";  
    s_i_D4   <= "10101011010101010101010101010101";  
    s_i_D5   <= "10101011010101010101010101010101";  
    s_i_D6   <= "10101011010101010101010101010101";  
    s_i_D7   <= "10101011010101010101010101010101";  
    s_i_D8   <= "10101011010101010101010101010101"; 
    s_i_D9   <= "10101011010101010101010101010101";  
    s_i_D10  <= "10101011010101010101010101010101"; 
    s_i_D11  <= "10101011010101010101010101010101";  
    s_i_D12  <= "10101011010101010101010101010101";  
    s_i_D13  <= "10101011010101010101010101010101";  
    s_i_D14  <= "10101011010101010101010101010101"; 
    s_i_D15  <= "10101011010101010101010101010101";  
    s_i_D16  <= "10101011010101010101010101010101";  
    s_i_D17  <= "10101011010101010101010101010101";  
    s_i_D18  <= "10101011010101010101010101010101";  
    s_i_D19  <= "10101011010101010101010101010101"; 
    s_i_D20  <= "10101011010101010101010101010101";  
    s_i_D21  <= "10101011010101010101010101010101";  
    s_i_D22  <= "10101011010101010101010101010101"; 
    s_i_D23  <= "10101011010101010101010101010101";  
    s_i_D24  <= "10101011010101010101010101010101";  
    s_i_D25  <= "10101011010101010101010101010101"; 
    s_i_D26  <= "10101011010101010101010101010101";  
    s_i_D27  <= "10101011010101010101010101010101";  
    s_i_D28  <= "10101011010101010101010101010101";  
    s_i_D29  <= "10101011010101010101010101010101";  
    s_i_D30  <= "10101011010101010101010101010101";  
    s_i_D31  <= "00000000000000000000000000000000";  
    s_i_S    <= "11111";  
    wait for gCLK_HPER*2;

  

  end process;

end mixed;
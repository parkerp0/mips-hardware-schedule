-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_regfile.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for the register file.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;  -- For logic types I/O
library std;
use std.env.all;                -- For hierarchical/external signals
use std.textio.all;             -- For basic I/O

-- Usually name your testbench similar to below for clarity tb_<name>
-- TODO: change all instances of tb_mux2t1 to reflect the new testbench.
entity tb_regfile is
  generic(gCLK_HPER   : time := 50 ns);   -- Generic for half of the clock cycle period
end tb_regfile;

architecture mixed of tb_regfile is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component regfile is
  generic(N : integer := 32);
  port(i_CLK  : in std_logic;                        
       i_RST  : in std_logic;                         
       i_WE   : in std_logic;                          
       i_S : in std_logic_vector(4 downto 0);
       i_D : in std_logic_vector(N-1 downto 0);
       i_1S, i_2S : in std_logic_vector(4 downto 0);
       o_1Out, o_2Out : out std_logic_vector(N-1 downto 0));
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK, RST : std_logic;

-- TODO: change input and output signals as needed.
signal s_WE  : std_logic;
signal s_i_S : std_logic_vector(4 downto 0);
signal s_i_D : std_logic_vector(31 downto 0);
signal s_i_1S, s_i_2S : std_logic_vector(4 downto 0);
signal s_o_o1Out, s_o_o2Out : std_logic_vector(31 downto 0);

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: regfile
  port map(
            i_CLK   => CLK,
            i_RST   => RST,
            i_WE    => s_WE,
            i_S     => s_i_S,
            i_D     => s_i_D,
            i_1S    => s_i_1S,
            i_2S    => s_i_2S,           
            o_1Out  => s_o_o1Out,
            o_2Out  => s_o_o2Out);

  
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

    -- Reset the register file
    RST   <= '1';
    s_WE    <= '0';
    s_i_S     <= "00000";
    s_i_D     <= "11111111111111111111111111111111";
    s_i_1S    <= "00000";
    s_i_2S    <= "00000";

    wait for cCLK_PER;

    -- Write number
    RST   <= '0';
    s_WE    <= '1';
    s_i_S     <= "10000";
    s_i_D     <= "10000000000000000000000000000000";
    s_i_1S    <= "10000";
    s_i_2S    <= "01010";

    wait for cCLK_PER;

    -- Keep the number
    RST   <= '0';
    s_WE    <= '0';
    s_i_S     <= "10000";
    s_i_D     <= "11111111111111111111111111111111";
    s_i_1S    <= "10000";
    s_i_2S    <= "11111";

    wait for cCLK_PER;

    -- Write 0
    RST   <= '0';
    s_WE    <= '1';
    s_i_S     <= "00100";
    s_i_D     <= "00000000000000000000000000000000";
    s_i_1S    <= "00000";
    s_i_2S    <= "00100";

    wait for cCLK_PER;

    -- Keep 0
    RST   <= '0';
    s_WE    <= '0';
    s_i_S     <= "00100";
    s_i_D     <= "11111111111111111111111111111111";
    s_i_1S    <= "00000";
    s_i_2S    <= "00100";

    wait for cCLK_PER;
 

       wait;
  end process;

end mixed;
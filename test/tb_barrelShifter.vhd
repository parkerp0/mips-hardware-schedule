-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------
-- tb_mysecondmipsdatapath.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a testbench for my second MIPS datapath.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_textio.all;  -- For logic types I/O
library std;
use std.env.all;                -- For hierarchical/external signals
use std.textio.all;             -- For basic I/O

-- Usually name your testbench similar to below for clarity tb_<name>
-- TODO: change all instances of tb_mux2t1 to reflect the new testbench.
entity tb_barrelShifter is
  generic(gCLK_HPER   : time := 50 ns);   -- Generic for half of the clock cycle period
end tb_barrelShifter;

architecture mixed of tb_barrelShifter is

-- Define the total clock period time
constant cCLK_PER  : time := gCLK_HPER * 2;

-- We will be instantiating our design under test (DUT), so we need to specify its
-- component interface.
-- TODO: change component declaration as needed.
component barrelShifter is
  generic (N : integer := 32);
  port(i_D       : in  std_logic_vector(N-1 downto 0);
       i_SH1     : in std_logic;
       i_SH2     : in std_logic;
       i_SH4     : in std_logic;
       i_SH8     : in std_logic;
       i_SH16    : in std_logic;
       i_dir     : in std_logic;
       i_type    : in std_logic;
       o_Q       : out std_logic_vector(N-1 downto 0));
end component;

-- Create signals for all of the inputs and outputs of the file that you are testing
-- := '0' or := (others => '0') just make all the signals start at an initial value of zero
signal CLK: std_logic;

-- TODO: change input and output signals as needed.
signal s_i_D         : std_logic_vector(31 downto 0);
signal s_i_SH1       : std_logic;
signal s_i_SH2       : std_logic;
signal s_i_SH4       : std_logic;
signal s_i_SH8       : std_logic;
signal s_i_SH16      : std_logic;
signal s_i_dir       : std_logic;
signal s_i_type      : std_logic;
signal s_o_Q         : std_logic_vector(31 downto 0);

begin

  -- TODO: Actually instantiate the component to test and wire all signals to the corresponding
  -- input or output. Note that DUT0 is just the name of the instance that can be seen 
  -- during simulation. What follows DUT0 is the entity name that will be used to find
  -- the appropriate library component during simulation loading.
  DUT0: barrelShifter
  port map(
            i_D        => s_i_D,
            i_SH1      => s_i_SH1,
            i_SH2      => s_i_SH2,
            i_SH4      => s_i_SH4,
            i_SH8      => s_i_SH8,
            i_SH16     => s_i_SH16,
            i_dir      => s_i_dir, 
     	    i_type     => s_i_type,
            o_Q        => s_o_Q);

  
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

-- srl 0 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- srl 1 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '1';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- srl 2 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '1';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- sra 2 
s_i_D         <= "00110000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '1';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '1';
wait for cCLK_PER;

-- srl 4 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '1';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- srl 8 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '1';
s_i_SH16      <= '0';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- sra 16 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '1';
s_i_dir       <= '0';
s_i_type      <= '1';
wait for cCLK_PER;

-- srl 31 
s_i_D         <= "11000000000000000000000000000000";
s_i_SH1       <= '1';
s_i_SH2       <= '1';
s_i_SH4       <= '1';
s_i_SH8       <= '1';
s_i_SH16      <= '1';
s_i_dir       <= '0';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 0 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 1 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '1';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 2 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '0';
s_i_SH2       <= '1';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 4 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '1';
s_i_SH8       <= '0';
s_i_SH16      <= '0';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 8 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '1';
s_i_SH16      <= '0';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 16 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '0';
s_i_SH2       <= '0';
s_i_SH4       <= '0';
s_i_SH8       <= '0';
s_i_SH16      <= '1';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;

-- sll 31 
s_i_D         <= "00000000000000000000000000000011";
s_i_SH1       <= '1';
s_i_SH2       <= '1';
s_i_SH4       <= '1';
s_i_SH8       <= '1';
s_i_SH16      <= '1';
s_i_dir       <= '1';
s_i_type      <= '0';
wait for cCLK_PER;



       wait;
  end process;

end mixed;
-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- tb_G_N_registers.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a simple VHDL testbench for the
-- 32-32 bit registers.
--
--
-- NOTES:
--
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity tb_G_N_registers is
  generic(gCLK_HPER   : time := 50 ns);
end tb_G_N_registers;

architecture mixed of tb_G_N_registers is
  
  -- Calculate the clock period as twice the half-period
  constant cCLK_PER  : time := gCLK_HPER * 2;


  component G_N_registers
    port(i_CLK       : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
        i_D          : in std_logic_vector(31 downto 0);     -- Data value input
       o_Q0          : out std_logic_vector(31 downto 0);
       o_Q1          : out std_logic_vector(31 downto 0);
       o_Q2          : out std_logic_vector(31 downto 0);
       o_Q3          : out std_logic_vector(31 downto 0);
       o_Q4          : out std_logic_vector(31 downto 0);
       o_Q5          : out std_logic_vector(31 downto 0);
       o_Q6          : out std_logic_vector(31 downto 0);
       o_Q7          : out std_logic_vector(31 downto 0);
       o_Q8          : out std_logic_vector(31 downto 0);
       o_Q9          : out std_logic_vector(31 downto 0);
       o_Q10         : out std_logic_vector(31 downto 0);
       o_Q11         : out std_logic_vector(31 downto 0);
       o_Q12         : out std_logic_vector(31 downto 0);
       o_Q13         : out std_logic_vector(31 downto 0);
       o_Q14         : out std_logic_vector(31 downto 0);
       o_Q15         : out std_logic_vector(31 downto 0);
       o_Q16         : out std_logic_vector(31 downto 0);
       o_Q17         : out std_logic_vector(31 downto 0);
       o_Q18         : out std_logic_vector(31 downto 0);
       o_Q19         : out std_logic_vector(31 downto 0);
       o_Q20         : out std_logic_vector(31 downto 0);
       o_Q21         : out std_logic_vector(31 downto 0);
       o_Q22         : out std_logic_vector(31 downto 0);
       o_Q23         : out std_logic_vector(31 downto 0);
       o_Q24         : out std_logic_vector(31 downto 0);
       o_Q25         : out std_logic_vector(31 downto 0);
       o_Q26         : out std_logic_vector(31 downto 0);
       o_Q27         : out std_logic_vector(31 downto 0);
       o_Q28         : out std_logic_vector(31 downto 0);
       o_Q29         : out std_logic_vector(31 downto 0);
       o_Q30         : out std_logic_vector(31 downto 0);
       o_Q31         : out std_logic_vector(31 downto 0));
  end component;



--  type array_32x32 is array (0 to 31) of std_logic_vector(31 downto 0);
  signal s_CLK, s_RST, s_WE  : std_logic;
  signal s_D : std_logic_vector(31 downto 0);
  type reg_array is array(0 to 31) of std_logic_vector(31 downto 0);
  signal s_Q : reg_array;

begin

  DUT: G_N_registers 
  port map(i_CLK => s_CLK, 
           i_RST => s_RST,
           i_WE  => s_WE,
           i_D   => s_D,
	   o_Q0   => s_Q(0),
	   o_Q1   => s_Q(1),
	   o_Q2   => s_Q(2),
	   o_Q3   => s_Q(3),
	   o_Q4   => s_Q(4),
	   o_Q5   => s_Q(5),
	   o_Q6   => s_Q(6),
	   o_Q7   => s_Q(7),
	   o_Q8   => s_Q(8),
	   o_Q9   => s_Q(9),
	   o_Q10   => s_Q(10),
	   o_Q11   => s_Q(11),
	   o_Q12   => s_Q(12),
	   o_Q13   => s_Q(13),
	   o_Q14   => s_Q(14),
	   o_Q15   => s_Q(15),
	   o_Q16   => s_Q(16),
	   o_Q17   => s_Q(17),
	   o_Q18   => s_Q(18),
	   o_Q19   => s_Q(19),
	   o_Q20   => s_Q(20),
	   o_Q21   => s_Q(21),
	   o_Q22   => s_Q(22),
	   o_Q23   => s_Q(23),
	   o_Q24   => s_Q(24),
	   o_Q25   => s_Q(25),
	   o_Q26   => s_Q(26),
	   o_Q27   => s_Q(27),
	   o_Q28   => s_Q(28),
	   o_Q29   => s_Q(29),
	   o_Q30   => s_Q(30),
	   o_Q31   => s_Q(31));

  -- This process sets the clock value (low for gCLK_HPER, then high
  -- for gCLK_HPER). Absent a "wait" command, processes restart 
  -- at the beginning once they have reached the final statement.
  P_CLK: process
  begin
    s_CLK <= '0';
    wait for gCLK_HPER;
    s_CLK <= '1';
    wait for gCLK_HPER;
  end process;
  
  -- Testbench process  
  P_TB: process
  begin
    -- Reset the FF
    s_RST <= '1';
    s_WE  <= '0';
    s_D   <= "00000000000000000000000000000000";
    wait for cCLK_PER;

    -- Store '1'
    s_RST <= '0';
    s_WE  <= '1';
    s_D   <= "10010110101010101010101001010101";
    wait for cCLK_PER;  

    -- Keep '1'
    s_RST <= '0';
    s_WE  <= '0';
    s_D   <= "10010110101010101010101001010101";
    wait for cCLK_PER;  

    -- Store '0'    
    s_RST <= '0';
    s_WE  <= '1';
    s_D   <= "00000000000000000000000000000000";
    wait for cCLK_PER;  

    -- Keep '0'
    s_RST <= '0';
    s_WE  <= '0';
    s_D   <= "10010110101010101010101001010101";
    wait for cCLK_PER;  

    wait;
  end process;
  
end mixed;
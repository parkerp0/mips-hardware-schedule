-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- register_N.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of 32
-- registers with 32 bits.
--
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity G_N_registers is
  generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32. 
  port(i_CLK         : in std_logic;                          -- Clock input
       i_RST         : in std_logic;                          -- Reset input
       i_WE          : in std_logic;                          -- Write enable input
       i_R           : in std_logic_vector(N-1 downto 0);
       i_D           : in std_logic_vector(N-1 downto 0);     -- Data value input
       o_Q0          : out std_logic_vector(N-1 downto 0);
       o_Q1          : out std_logic_vector(N-1 downto 0);
       o_Q2          : out std_logic_vector(N-1 downto 0);
       o_Q3          : out std_logic_vector(N-1 downto 0);
       o_Q4          : out std_logic_vector(N-1 downto 0);
       o_Q5          : out std_logic_vector(N-1 downto 0);
       o_Q6          : out std_logic_vector(N-1 downto 0);
       o_Q7          : out std_logic_vector(N-1 downto 0);
       o_Q8          : out std_logic_vector(N-1 downto 0);
       o_Q9          : out std_logic_vector(N-1 downto 0);
       o_Q10         : out std_logic_vector(N-1 downto 0);
       o_Q11         : out std_logic_vector(N-1 downto 0);
       o_Q12         : out std_logic_vector(N-1 downto 0);
       o_Q13         : out std_logic_vector(N-1 downto 0);
       o_Q14         : out std_logic_vector(N-1 downto 0);
       o_Q15         : out std_logic_vector(N-1 downto 0);
       o_Q16         : out std_logic_vector(N-1 downto 0);
       o_Q17         : out std_logic_vector(N-1 downto 0);
       o_Q18         : out std_logic_vector(N-1 downto 0);
       o_Q19         : out std_logic_vector(N-1 downto 0);
       o_Q20         : out std_logic_vector(N-1 downto 0);
       o_Q21         : out std_logic_vector(N-1 downto 0);
       o_Q22         : out std_logic_vector(N-1 downto 0);
       o_Q23         : out std_logic_vector(N-1 downto 0);
       o_Q24         : out std_logic_vector(N-1 downto 0);
       o_Q25         : out std_logic_vector(N-1 downto 0);
       o_Q26         : out std_logic_vector(N-1 downto 0);
       o_Q27         : out std_logic_vector(N-1 downto 0);
       o_Q28         : out std_logic_vector(N-1 downto 0);
       o_Q29         : out std_logic_vector(N-1 downto 0);
       o_Q30         : out std_logic_vector(N-1 downto 0);
       o_Q31         : out std_logic_vector(N-1 downto 0));
end G_N_registers;

architecture structural of G_N_registers is

  component register_N is
    port(i_CLK               : in std_logic;
         i_RST               : in std_logic;
         i_WE                : in std_logic;
         i_D	  	     : in std_logic_vector(N-1 downto 0);
	 o_Q                 : out std_logic_vector(N-1 downto 0));
  end component; 

  type reg_array is array(0 to N-1) of std_logic_vector(31 downto 0);
  signal s_Q : reg_array;

  
begin


   gen_regs: for i in 0 to N-1 generate
     reg : register_N port MAP (i_CLK => i_CLK,
				i_RST => i_RST,
				i_WE  => i_WE,
			        i_D   => i_D,
			        o_Q   => s_Q(i));
  end generate gen_regs;

  o_Q0  <= (others => '0');
  o_Q1  <= s_Q(1)  when i_R = "00000000000000000000000000000010" else (others => '0');
  o_Q2  <= s_Q(2)  when i_R = "00000000000000000000000000000100" else (others => '0');
  o_Q3  <= s_Q(3)  when i_R = "00000000000000000000000000001000" else (others => '0');
  o_Q4  <= s_Q(4)  when i_R = "00000000000000000000000000010000" else (others => '0');
  o_Q5  <= s_Q(5)  when i_R = "00000000000000000000000000100000" else (others => '0');
  o_Q6  <= s_Q(6)  when i_R = "00000000000000000000000001000000" else (others => '0');
  o_Q7  <= s_Q(7)  when i_R = "00000000000000000000000010000000" else (others => '0');
  o_Q8  <= s_Q(8)  when i_R = "00000000000000000000000100000000" else (others => '0');
  o_Q9  <= s_Q(9)  when i_R = "00000000000000000000001000000000" else (others => '0');
  o_Q10 <= s_Q(10) when i_R = "00000000000000000000010000000000" else (others => '0');
  o_Q11 <= s_Q(11) when i_R = "00000000000000000000100000000000" else (others => '0');
  o_Q12 <= s_Q(12) when i_R = "00000000000000000001000000000000" else (others => '0');
  o_Q13 <= s_Q(13) when i_R = "00000000000000000010000000000000" else (others => '0');
  o_Q14 <= s_Q(14) when i_R = "00000000000000000100000000000000" else (others => '0');
  o_Q15 <= s_Q(15) when i_R = "00000000000000001000000000000000" else (others => '0');
  o_Q16 <= s_Q(16) when i_R = "00000000000000010000000000000000" else (others => '0');
  o_Q17 <= s_Q(17) when i_R = "00000000000000100000000000000000" else (others => '0');
  o_Q18 <= s_Q(18) when i_R = "00000000000001000000000000000000" else (others => '0');
  o_Q19 <= s_Q(19) when i_R = "00000000000010000000000000000000" else (others => '0');
  o_Q20 <= s_Q(20) when i_R = "00000000000100000000000000000000" else (others => '0');
  o_Q21 <= s_Q(21) when i_R = "00000000001000000000000000000000" else (others => '0');
  o_Q22 <= s_Q(22) when i_R = "00000000010000000000000000000000" else (others => '0');
  o_Q23 <= s_Q(23) when i_R = "00000000100000000000000000000000" else (others => '0');
  o_Q24 <= s_Q(24) when i_R = "00000001000000000000000000000000" else (others => '0');
  o_Q25 <= s_Q(25) when i_R = "00000010000000000000000000000000" else (others => '0');
  o_Q26 <= s_Q(26) when i_R = "00000100000000000000000000000000" else (others => '0');
  o_Q27 <= s_Q(27) when i_R = "00001000000000000000000000000000" else (others => '0');
  o_Q28 <= s_Q(28) when i_R = "00010000000000000000000000000000" else (others => '0');
  o_Q29 <= s_Q(29) when i_R = "00100000000000000000000000000000" else (others => '0');
  o_Q30 <= s_Q(30) when i_R = "01000000000000000000000000000000" else (others => '0');
  o_Q31 <= s_Q(31) when i_R = "10000000000000000000000000000000" else (others => '0');




end structural;
-------------------------------------------------------------------------
-- Will Roepsch & Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- Reg_IF.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This is the basis for each reg file in the multie stage 
--
-- NOTES:
-- 10/31/24:.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity Reg_IF is
  generic(N : integer := 64); 
  port(i_CLK        : in std_logic;                          -- Clock input
       i_RST        : in std_logic;                          -- Reset input
       i_WE         : in std_logic;                          -- Write enable input
       i_PCNext     : in std_logic_vector((N/2)-1 downto 0);  -- lower 32 bits 31-0
       i_Inst       : in std_logic_vector(N-1 downto N/2);   --upper 32 bits 63-32
       i_flush      : in std_logic;
       o_PCNext     : out std_logic_vector((N/2)-1 downto 0);   
       o_Inst	      : out std_logic_vector(N-1 downto N/2));

end Reg_IF;

architecture structural of Reg_IF is

  component dffg is
    port(i_CLK               : in std_logic;
      i_RST               : in std_logic;
      i_WE                : in std_logic;
      i_D	  	     : in std_logic;
	    o_Q                 : out std_logic);
  end component; 

  component mux2t1_N
    generic(N : integer := 32); 
    port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(N-1 downto 0);
       i_D1         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
   end component;

    signal flushPipe: std_logic_vector(N-1 downto N/2);
begin

  flushMux: mux2t1_N generic map(N => 32)
  port map(
    i_S => i_flush,
    i_D0 => i_Inst,
    i_D1 => x"00000000",
    o_O => flushPipe);
  
  RegGenPCNext: for i in 0 to N/2-1 generate
    RegPCNext: dffg port map(
      i_CLK      => i_CLK,     
      i_RST      => i_RST,  
      i_WE       => i_WE,  
	    i_D	       => i_PCNext(i),
      o_Q        => o_PCNext(i)); 
  end generate RegGenPCNext;

 RegGenInst: for i in N/2 to N-1 generate
    RegInst: dffg port map(
      i_CLK      => i_CLK,     
      i_RST      => i_RST,  
      i_WE       => i_WE,  
	    i_D	       => flushPipe(i),
      o_Q        => o_Inst(i)); 
  end generate RegGenInst; 

end structural;
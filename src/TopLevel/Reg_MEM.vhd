-------------------------------------------------------------------------
-- Will Roepsch & Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- Reg_MEM.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This is the basis for each reg file in the multie stage based on this datasheet (https://docs.google.com/spreadsheets/d/1xg1Tv6Q-HieemyrkEzae66vk2uwe8BdDcx5cSPULhew/edit?usp=sharing)
--
--
-- NOTES:
-- 10/31/24:.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity Reg_MEM is
  --generic(N : integer := 64); 
  port(i_CLK        : in std_logic;                          -- Clock input
       i_RST        : in std_logic;                          -- Reset input
       i_WE         : in std_logic;                          -- Write enable input

	i_ReadDataMEM	  : in std_logic_vector(31 downto 0);  -- data out of mem (Read data) 
        i_AluOutMEM      : in std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt)
	i_WriteRegMEM       : in std_logic_vector(68 downto 64);	--Write Reg from MEM
	i_ControlBusMEM       : in std_logic_vector(70 downto 69);	--All std logic in a bus 

	o_ReadDataMEM	  : out std_logic_vector(31 downto 0);  -- data out of mem (Read data) 
        o_AluOutMEM      : out std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt)
	o_WriteRegMEM       : out std_logic_vector(68 downto 64);	--Write Reg
	o_ControlBusMEM       : out std_logic_vector(70 downto 69));	--All std logic in a bus 

end Reg_MEM;

architecture structural of Reg_MEM is

  component dffg is
    port(i_CLK               : in std_logic;
         i_RST               : in std_logic;
         i_WE                : in std_logic;
         i_D	  	     : in std_logic;
	 o_Q                 : out std_logic);
  end component; 

begin
  
  RegGenReadDataMEM: for i in 0 to 31 generate
    RegReadDataMEM: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ReadDataMEM(i),
              o_Q        => o_ReadDataMEM(i)); 
  end generate RegGenReadDataMEM;

 RegGenAluOutMEM: for i in 32 to 63 generate
    RegAluOutMEM: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_AluOutMEM(i),
              o_Q        => o_AluOutMEM(i)); 
  end generate RegGenAluOutMEM; 


 RegGenWriteRegMEM: for i in 64 to 68 generate
    RegWriteRegMEM: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_WriteRegMEM(i),
              o_Q        => o_WriteRegMEM(i)); 
  end generate RegGenWriteRegMEM;

 RegGenControlBusMEM: for i in 69 to 70 generate
    RegControlBusMEM: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ControlBusMEM(i),
              o_Q        => o_ControlBusMEM (i)); 
  end generate RegGenControlBusMEM;

end structural;
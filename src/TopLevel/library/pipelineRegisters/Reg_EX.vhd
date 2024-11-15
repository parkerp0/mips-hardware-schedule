-------------------------------------------------------------------------
-- Will Roepsch & Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- Reg_EX.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This is the basis for each reg file in the multie stage based on this datasheet (https://docs.google.com/spreadsheets/d/1xg1Tv6Q-HieemyrkEzae66vk2uwe8BdDcx5cSPULhew/edit?usp=sharing)
--
--
-- NOTES:
-- 10/31/24:.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity Reg_EX is
  --generic(N : integer := 64); 
  port(i_CLK        : in std_logic;                          -- Clock input
       i_RST        : in std_logic;                          -- Reset input
       i_WE         : in std_logic;                          -- Write enable input

       i_PCpassEX	  : in std_logic_vector(31 downto 0);  --Brench target
        i_AluOutEX      : in std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
	i_ReadData2EX       : in std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
	i_WriteRegEX       : in std_logic_vector(100 downto 96);	--Write Reg
	i_ControlBusEX       : in std_logic_vector(112 downto 101);	--All std logic in a bus 
  i_ovfEX : in std_logic;
  o_ovfMEM : out std_logic;

	o_PCpassEX	  : out std_logic_vector(31 downto 0);  --Brench target
        o_AluOutEX      : out std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
	o_ReadData2EX       : out std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
	o_WriteRegEX       : out std_logic_vector(100 downto 96);	--Write Reg
	o_ControlBusEX       : out std_logic_vector(112 downto 101));	--All std logic in a bus 

end Reg_EX;

architecture structural of Reg_EX is

  component dffg is
    port(i_CLK               : in std_logic;
         i_RST               : in std_logic;
         i_WE                : in std_logic;
         i_D	  	     : in std_logic;
	 o_Q                 : out std_logic);
  end component; 

begin

  OVF: dffg port map(
    i_CLK => i_CLK,
    i_RST => i_RST,
    i_WE => i_WE,
    i_D => i_ovfEX,
    o_Q => o_ovfMEM);
  
  RegGenBranchTargetEX: for i in 0 to 31 generate
    RegBranchTargetEX: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_PCpassEX(i),
              o_Q        => o_PCpassEX(i)); 
  end generate RegGenBranchTargetEX;

 RegGenAluOutEX: for i in 32 to 63 generate
    RegAluOutEX: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_AluOutEX(i),
              o_Q        => o_AluOutEX(i)); 
  end generate RegGenAluOutEX; 

 RegGenReadData2EX: for i in 64 to 95 generate
    RegReadData2EX: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ReadData2EX(i),
              o_Q        => o_ReadData2EX(i)); 
  end generate RegGenReadData2EX; 

 RegGenWriteRegEX: for i in 96 to 100 generate
    RegWriteRegEX: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_WriteRegEX(i),
              o_Q        => o_WriteRegEX(i)); 
  end generate RegGenWriteRegEX;

 RegGenControlBusEX: for i in 101 to 112 generate
    RegControlBusEX: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ControlBusEX(i),
              o_Q        => o_ControlBusEX (i)); 
  end generate RegGenControlBusEX;

end structural;
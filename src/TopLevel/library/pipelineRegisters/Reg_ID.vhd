-------------------------------------------------------------------------
-- Will Roepsch & Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- Reg_ID.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This is the basis for each reg file in the multie stage  based on this datasheet (https://docs.google.com/spreadsheets/d/1xg1Tv6Q-HieemyrkEzae66vk2uwe8BdDcx5cSPULhew/edit?usp=sharing)
--
-- NOTES:
-- 10/31/24:.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity Reg_ID is
  --generic(N : integer := 131); 
  port( i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
--DataPath 
        i_PCNextID	  : in std_logic_vector(31 downto 0);  --PC +4
        i_ReadData1ID       : in std_logic_vector(63 downto 32);   	--Read data 1
	i_ReadData2ID       : in std_logic_vector(95 downto 64); 		--Read Data 2
	i_SignExtendID      : in std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
  i_RsID            : in std_logic_vector(4 downto 0);
	i_RtID	          : in std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	i_RdID              : in std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
  i_RegJumpTarget : in std_logic_vector(25 downto 0);
--Control Signals
	i_ALUOPID	   : in std_logic_vector(141 downto 138);
	i_ControlID        : in std_logic_vector(153 downto 142);  
  i_flush  : in std_logic;
  i_ID_inst     : in std_logic_vector (31 downto 0);
	

--DataPath OUTPUT

        o_PCNextID	  : out std_logic_vector(31 downto 0);  	--PC +4
        o_ReadData1ID       : out std_logic_vector(63 downto 32);   	--Read data 1
	o_ReadData2ID       : out std_logic_vector(95 downto 64); 	--Read Data 2
	o_SignExtendID      : out std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
  o_RsID            : out std_logic_vector(4 downto 0);
	o_RtID	          : out std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	o_RdID              : out std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
  o_RegJumpTarget : out std_logic_vector(25 downto 0);
--Control Signals
	o_ALUOPID	   : out std_logic_vector(141 downto 138);
	o_ControlID        : out std_logic_vector(153 downto 142);
  o_EX_inst       : out std_logic_vector(31 downto 0));  

end Reg_ID;

architecture structural of Reg_ID is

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

   signal flushPipe : std_logic_vector(153 downto 142);

begin
  ----------------------------------------------------------------------------------------------------------------------------
  flushMux: mux2t1_N generic map(N => 12)
  port map(
    i_S => i_flush,
    i_D0 => i_ControlID,
    i_D1 => "000000000000",
    o_O => flushPipe);
  
  RegGenPCNextID: for i in 0 to 31 generate
    RegPCNextID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_PCNextID(i),
              o_Q        => o_PCNextID(i)); 
  end generate RegGenPCNextID;

 RegGenReadData1ID: for i in 32 to 63 generate
    RegReadData1ID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ReadData1ID(i),
              o_Q        => o_ReadData1ID(i)); 
  end generate RegGenReadData1ID; 

 RegGenReadData2ID: for i in 64 to 95 generate
    RegReadData2ID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ReadData2ID(i),
              o_Q        => o_ReadData2ID(i)); 
  end generate RegGenReadData2ID; 

 RegGenSignExtendID: for i in 96 to 127 generate
    RegSignExtendID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_SignExtendID(i),
              o_Q        => o_SignExtendID(i)); 
  end generate RegGenSignExtendID;

  RegGenRsID: for i in 0 to 4 generate
  RegRsIDg: dffg port map(
            i_CLK      => i_CLK,     
            i_RST      => i_RST,  
            i_WE       => i_WE,  
      i_D	 => i_RsID(i),
            o_Q        => o_RsID(i)); 
end generate RegGenRsID;

 RegGenRtID: for i in 128 to 132 generate
    RegRtIDg: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_RtID(i),
              o_Q        => o_RtID(i)); 
  end generate RegGenRtID;

 RegGenRdID: for i in 133 to 137 generate
    RegRdIDg: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_RdID(i),
              o_Q        => o_RdID(i)); 
  end generate RegGenRdID;

  RegGenjumpID: for i in 0 to 25 generate --jump address
    RegJumpTarget: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	          i_D	 => i_regJumpTarget(i),
              o_Q        => o_regJumpTarget(i)); 
  end generate RegGenjumpID;

-----------------------------------------------------------------------------------------------------------------------------------------
--control
 RegGenALUOPID: for i in 138 to 141 generate
    RegALUOPID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => i_ALUOPID(i),
              o_Q        => o_ALUOPID(i)); 
  end generate RegGenALUOPID;

 RegGenControlID: for i in 142 to 153 generate
    RegControlID: dffg port map(
              i_CLK      => i_CLK,     
              i_RST      => i_RST,  
              i_WE       => i_WE,  
	      i_D	 => flushPipe(i),
              o_Q        => o_ControlID(i)); 
  end generate RegGenControlID;

  RegGenEXInst: for i in 0 to 31 generate
    RegEXInst: dffg port map(
            i_CLK      => i_CLK,     
            i_RST      => i_RST,  
            i_WE       => i_WE,  
            i_D	       => i_ID_inst(i),
            o_Q        => o_EX_inst(i)); 
end generate RegGenEXInst;



  -- process(i_flush, i_ID_inst)
  -- begin
  --   if (i_flush = '1') then
  --     o_EX_inst  <= x"00000000";
  --     end if;
  -- end process;
	
end structural;
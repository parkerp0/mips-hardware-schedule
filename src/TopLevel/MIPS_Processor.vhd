-------------------------------------------------------------------------
-- Will Roepsch
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- MIPS_Processor.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This is the MIPS procssing unit the is a culmanation of all of the steps before.    
-- 
--
-- 01/29/2019 by H3::Design created.
--10/31/2024 by Will Roepsch :.addded Registers for multicycle design
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;

library work;
use work.MIPS_types.all;

entity MIPS_Processor is
  generic(N : integer := DATA_WIDTH);
  port(iCLK            : in std_logic;
       iRST            : in std_logic;
       iInstLd         : in std_logic;
       iInstAddr       : in std_logic_vector(N-1 downto 0);
       iInstExt        : in std_logic_vector(N-1 downto 0);
       oALUOut         : out std_logic_vector(N-1 downto 0)); -- DONE: TODO: Hook this up to the output of the ALU. It is important for synthesis that you have this output that can effectively be impacted by all other components so they are not optimized away.

end  MIPS_Processor;


architecture structure of MIPS_Processor is

  -- Required data memory signals
  signal s_DMemWr       : std_logic; -- TODO: use this signal as the final active high data memory write enable signal
  signal s_DMemAddr     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory address input
  signal s_DMemData     : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the final data memory data input
  signal s_DMemOut      : std_logic_vector(N-1 downto 0); -- TODO: use this signal as the data memory output
 
  -- Required register file signals 
  signal s_RegWr        : std_logic; -- DONE: TODO: use this signal as the final active high write enable input to the register file
  signal s_RegWrAddr    : std_logic_vector(4 downto 0); -- DONE: TODO: use this signal as the final destination register address input
  signal s_RegWrData    : std_logic_vector(N-1 downto 0); -- DONE: TODO: use this signal as the final data memory data input

  -- Required instruction memory signals
  signal s_IMemAddr     : std_logic_vector(N-1 downto 0); -- Do not assign this signal, assign to s_NextInstAddr instead
  signal s_NextInstAddr : std_logic_vector(N-1 downto 0); -- TODO: use this signal as your intended final instruction memory address input.
  signal s_Inst         : std_logic_vector(N-1 downto 0); -- DONE: TODO: use this signal as the instruction signal 

  -- Required halt signal -- for simulation
  signal s_Halt         : std_logic;  -- TODO: this signal indicates to the simulation that intended program execution has completed. (Opcode: 01 0100)

  -- Required overflow signal -- for overflow exception detection
  signal s_Ovfl         : std_logic;  -- TODO: this signal indicates an overflow exception would have been initiated



  component reg_N is
    generic(N : integer := 32);
    port(iD : in std_logic_vector(N-1 downto 0);
         iW : in std_logic;
         iClk : in std_logic;
         iRst : in std_logic;
         oD : out std_logic_vector(N-1 downto 0));
    end component;

	component adder_N is
		generic(N :integer := 32);
		port(
			iA : in std_logic_vector(N-1 downto 0);
			iB : in std_logic_vector(N-1 downto 0);
			iC : in std_logic;
			oC : out std_logic;
			oZ : out std_logic_vector(N-1 downto 0);
			oOvf : out std_logic);
		end component;

  component mem is
    generic(ADDR_WIDTH : integer ;
            DATA_WIDTH : integer );
    port( clk          : in std_logic;
          addr         : in std_logic_vector((ADDR_WIDTH-1) downto 0);
          data         : in std_logic_vector((DATA_WIDTH-1) downto 0);
          we           : in std_logic := '1';
          q            : out std_logic_vector((DATA_WIDTH -1) downto 0));
    end component;

  -- TODO: You may add any additional signals or components your implementation 
  --       requires below this comment
  component mux2t1_N
    generic(N : integer := 32); 
    port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(N-1 downto 0);
       i_D1         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
   end component;

  component regfile
    port(i_CLK          : in std_logic;                        
         i_RST          : in std_logic;                         
         i_WE           : in std_logic;   
         i_1S		: in std_logic_vector(4 downto 0);
	 i_2S     	: in std_logic_vector(4 downto 0);                       
         i_S            : in std_logic_vector(4 downto 0);
         i_D            : in std_logic_vector(N-1 downto 0);
         o_1Out		: out std_logic_vector(N-1 downto 0);
         o_2Out 	: out std_logic_vector(N-1 downto 0));
  end component; 
------------------------------------------------------------------------------------
  component ALU
    port(i_A     : in std_logic_vector(31 downto 0);
        i_B     : in std_logic_vector(31 downto 0);
        i_shamt : in std_logic_vector(4 downto 0);
        i_S     : in std_logic_vector(3 downto 0);
        o_Out   : out std_logic_vector(31 downto 0);
        o_Zero   : out std_logic;
        o_OVfl   : out std_logic ); 
  end component; 

  component extenders
    port(i_s_z    : in  std_logic;
         i_imm    : in  std_logic_vector(15 downto 0);                        
         o_exten  : out std_logic_vector(31 downto 0));
  end component;

-----------------------------------------------------------------------------------------------
  component ControlUnit
   port(opcode: in std_logic_vector(5 downto 0);--first 6 bits of instruction
        func: in std_logic_vector(5 downto 0);--function input, needed to decode jr ins
        aluSrc: out std_logic; --use immediate control value or register for source B of ALU
        aluControl: out std_logic_vector(3 downto 0);--4 lsb of opcode except for lui which is sll
        memToReg: out std_logic; --write from memory to a register
        regToMem: out std_logic; --write from a register to memory
        regWriteEn: out std_logic; --if an instruction writes a register
        regDst: out std_logic; --0= rt 1= rd as the write location for a register
        branch: out std_logic; --if an instruction wants a branch check
        jump: out std_logic; --if an instruction wants to jump to an immediate value
        jumpReg: out std_logic; --if a register value should be loaded into PC directly
        lui: out std_logic; --if the immediate value should be sll 16 before load
		extensionT: out std_logic; --0 if sign extension and 1 if zero extension
        branchInv: out std_logic; -- invert the zero bit for bne
        HALT: out std_logic; --stop running code
        JAL: out std_logic; --JAL FFS
        PCtoReg: out std_logic); --save the PC to a register for the JAL ins
 end component;
 component ALUControl
	port(   i_aluControl	:in std_logic_vector(3 downto 0);	--opcode
		i_function	:in std_logic_vector(5 downto 0);	--function
		o_aluBus	:out std_logic_vector(3 downto 0));
	end component;

component Reg_IF
	generic(N : integer := 64);
	port(i_CLK        : in std_logic;                          -- Clock input
       i_RST        : in std_logic;                          -- Reset input
       i_WE         : in std_logic;                          -- Write enable input
       i_PCNext     : in std_logic_vector((N/2)-1 downto 0);  -- lower 32 bits 31-0
       i_Inst       : in std_logic_vector(N-1 downto N/2);   --upper 32 bits 63-32
	   i_flush		: in std_logic;
       o_PCNext     : out std_logic_vector((N/2)-1 downto 0);   
       o_Inst	    : out std_logic_vector(N-1 downto N/2));
	end component;
	
component Reg_ID
	port(i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
--DataPath 
        i_PCNextID	  : in std_logic_vector(31 downto 0);  --PC +4
		i_ID_inst 		: in std_logic_vector(31 downto 0);
        i_ReadData1ID       : in std_logic_vector(63 downto 32);   	--Read data 1
	i_ReadData2ID       : in std_logic_vector(95 downto 64); 		--Read Data 2
	i_SignExtendID      : in std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
	i_RsId			  : in std_logic_vector(4 downto 0);
	i_RtID	          : in std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	i_RdID              : in std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
	i_regJumpTarget : in std_logic_vector(25 downto 0); --instr[25-0] for jump target building
--Control Signals
	i_ALUOPID	   : in std_logic_vector(141 downto 138);
	i_ControlID        : in std_logic_vector(153 downto 142); 
	i_flush			: in std_logic; 
	

--DataPath OUTPUT

        o_PCNextID	  : out std_logic_vector(31 downto 0);  	--PC +4
        o_ReadData1ID       : out std_logic_vector(63 downto 32);   	--Read data 1
	o_ReadData2ID       : out std_logic_vector(95 downto 64); 	--Read Data 2
	o_SignExtendID      : out std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
	o_RsID 				: out std_logic_vector(4 downto 0);
	o_RtID	          : out std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	o_RdID              : out std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
	o_regJumpTarget : out std_logic_vector(25 downto 0);
--Control Signals
	o_ALUOPID	   : out std_logic_vector(141 downto 138);
	o_ControlID        : out std_logic_vector(153 downto 142);
	o_EX_inst			: out std_logic_vector(31 downto 0));  

	end component;

component Reg_EX
	port(i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
		i_PCpassEX	  : in std_logic_vector(31 downto 0);  --PC passthrough
		i_AluOutEX      : in std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
		i_ReadData2EX       : in std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
		i_WriteRegEX       : in std_logic_vector(100 downto 96);	--Write Reg
		i_ControlBusEX       : in std_logic_vector(112 downto 101);	--All std logic in a bus 
		i_ovfEX : in std_logic;
		o_ovfMEM : out std_logic;
		o_PCpassEX	  : out std_logic_vector(31 downto 0);  --PC passthrough
		o_AluOutEX      : out std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
		o_ReadData2EX       : out std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
		o_WriteRegEX       : out std_logic_vector(100 downto 96);	--Write Reg
		o_ControlBusEX       : out std_logic_vector(112 downto 101));	--All std logic in a bus 
	end component;

component Reg_MEM
	port(i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
	i_ReadDataMEM	  : in std_logic_vector(31 downto 0);  -- data out of mem (Read data) 
	i_WBAlt      : in std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt)
	i_WriteRegMEM       : in std_logic_vector(68 downto 64);	--Write Reg from MEM
	i_ControlBusMEM       : in std_logic_vector(80 downto 69);	--All std logic in a bus 
	i_ovfMEM : in std_logic;
	o_ovfWB : out std_logic;
	o_ReadDataMEM	  : out std_logic_vector(31 downto 0);  -- data out of mem (Read data) 
	o_WBAlt      : out std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt)
	o_WriteRegMEM       : out std_logic_vector(68 downto 64);	--Write Reg
	o_ControlBusMEM       : out std_logic_vector(80 downto 69));	--All std logic in a bus 
	end component;

component forwardingUnit
     port (i_EX_aluSrc : in std_logic;
		  i_EX_regRs  : in std_logic_vector(4 downto 0);
          i_EX_regRt  : in std_logic_vector(4 downto 0);
          i_MEM_regRd  : in std_logic_vector(4 downto 0);
          i_WB_regRd : in std_logic_vector(4 downto 0);
          i_MEM_regWr  : in std_logic;
          i_WB_regWr : in std_logic;
          o_ForwardA  : out std_logic_vector(1 downto 0);
          o_ForwardB  : out std_logic_vector(1 downto 0);
          o_ForwardC  : out std_logic_vector(1 downto 0));
		  end component;

  component hazardDetectionUnit is
	port (i_ID_regRs    : in std_logic_vector(4 downto 0);
		  i_ID_regRt    : in std_logic_vector(4 downto 0);
		  i_EX_regRt    : in std_logic_vector(4 downto 0);
		  i_EX_memRead  : in std_logic;
--		  i_EX_takeControl: in std_logic;
--		  i_clk         : in std_logic;
		  o_PCWrite     : out std_logic;
		  o_IFWrite     : out std_logic;
		  o_stall 		: out std_logic);
--		  o_EXWrite       :  out std_logic;
--		  o_flush       : out std_logic); 
end component;

component mux4t1 
	port (i_S        : in std_logic_vector(1 downto 0);
	i_D0         : in std_logic_vector(N-1 downto 0); 
	i_D1         : in std_logic_vector(N-1 downto 0);
	i_D2         : in std_logic_vector(N-1 downto 0); 
	i_D3         : in std_logic_vector(N-1 downto 0);
	o_O          : out std_logic_vector(N-1 downto 0));
	end component;

  signal s_ID_A  : std_logic_vector(N-1 downto 0);
  signal s_ID_B  : std_logic_vector(N-1 downto 0);
  signal s_choose	: std_logic;
  signal s_ID_exten	: std_logic_VECTOR(N-1 downto 0);
  signal s_aluSrc	: std_logic;
  signal s_ID_aluCon	: std_logic_VECTOR(3 downto 0);
  signal s_Inv		: std_logic;
  signal s_branch	: std_logic;
  signal s_EX_zero		: std_logic;
  signal s_Mem2Reg	: std_logic;
  signal s_regDst	: std_logic;
  signal s_jump		: std_logic;
  signal s_jumpReg	: std_logic;
  signal s_lui		: std_logic;
  signal s_PC2Reg	: std_logic;
  signal s_EX_aluOut	: std_logic_VECTOR(N-1 downto 0);
  signal s_JAL : std_logic;
  signal s_EX_tempOVF: std_logic;
  signal s_stall : std_logic;
  signal s_flush: std_logic;
  
--cHazard Avoidence signals
	signal s_H_ID_control: std_logic; 
	signal s_H_EX_control: std_logic;

 --IF signals
 signal s_IF_flush : std_logic;
 signal s_IF_PCin : std_logic_vector(31 downto 0);
 signal s_IF_incOut : std_logic_vector(31 downto 0);
 signal s_IF_PCWrite : std_logic;
 signal s_IF_Write : std_logic;
 signal s_IF_realInst: std_logic_vector(31 downto 0);
 constant offset : std_logic_vector := x"00000004"; -- constant add offset for inc adder

 --ID signals 
 signal s_ID_PCpassthrough : std_logic_vector(31 downto 0);
 signal s_ID_ConBus	: std_logic_VECTOR(11 downto 0);
 signal s_ID_inst	: std_logic_VECTOR(N-1 downto 0);
 signal s_ID_realConBus : std_logic_vector(11 downto 0);

 --EX signals
 signal s_EX_inst  : std_logic_vector(N-1 downto 0);
 signal s_EX_flush : std_logic;
 signal s_EX_write : std_logic;
 signal s_EX_A		: std_logic_VECTOR(N-1 downto 0);
 signal s_EX_B		: std_logic_VECTOR(N-1 downto 0);
 signal s_EX_dataMem : std_logic_vector(N-1 downto 0);
 signal s_EX_conBus		: std_logic_VECTOR(11 downto 0);
 signal s_EX_PCout : std_logic_vector(31 downto 0);
 signal s_STOP 	: std_logic;
 signal s_EX_branchOut : std_logic_vector(31 downto 0);
 signal s_EX_jumpTarget : std_logic_vector(25 downto 0);
 signal s_EX_jumpTargetFinal : std_logic_vector(31 downto 0);
 signal s_EX_jMuxtoJrMux : std_logic_vector (31 downto 0);
 signal s_EX_finalTarget: std_logic_vector(31 downto 0);
 signal s_EX_takeControl: std_logic;
 signal s_EX_RegWrDstAddr	: std_logic_VECTOR(4 downto 0);
 signal s_EX_aluCon	: std_logic_VECTOR(3 downto 0);
 signal s_EX_Rd		: std_logic_VECTOR(4 downto 0);
 signal s_EX_Rt		: std_logic_VECTOR(4 downto 0);
 signal s_EX_Rs	    : std_logic_vector(4 downto 0);
 signal s_EX_exten	: std_logic_VECTOR(N-1 downto 0);
 signal s_EX_ForwardA  : std_logic_vector(1 downto 0);
 signal s_EX_ForwardB  : std_logic_vector(1 downto 0);
 signal s_EX_ForwardC  : std_logic_vector(1 downto 0);
 signal s_EX_STANFORDALUInputA : std_logic_vector(N-1 downto 0);
 signal s_EX_STANFORDALUINPUTB : std_logic_vector(N-1 downto 0);
 signal s_EX_aluop	: std_logic_VECTOR(3 downto 0);
 signal s_EX_shamt	: std_logic_vector(4 downto 0); 


 --MEM signals
 signal s_MEM_PCpass : std_logic_vector(31 downto 0);
 signal s_MEM_PCmux: std_logic_vector(31 downto 0);
 signal s_MEM_Contemp	: std_logic_VECTOR(11 downto 0);
 signal s_MEM_B		: std_logic_VECTOR(N-1 downto 0);
 signal s_MEM_WrReg	: std_logic_VECTOR(4 downto 0);
 signal s_MEM_ALUOut	: std_logic_VECTOR(N-1 downto 0);
 signal s_MEM_ovfPass :std_logic;

--WB signals
signal s_WB_ReadData	: std_logic_VECTOR(N-1 downto 0);
signal s_WB_ALUOutMEM	: std_logic_VECTOR(N-1 downto 0);
signal s_WB_Con		: std_logic_VECTOR(11 downto 0);
signal s_WB_WrRegTemp	: std_logic_VECTOR(4 downto 0);
signal s_WB_ovfPass : std_logic;

begin
 
  -- TODO: This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.
  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;

	pcInMuxIF: mux2t1_N generic map(N=>32) -- setlect either output of previous mux or rs to jump
	port map(
		i_S => s_EX_takeControl,
		i_D0 => s_IF_incOut,
		i_D1 =>s_EX_finalTarget,
		o_O => s_IF_PCin);


	pcReg: reg_N generic map(N=>32)--PC reg
    port map(
        iD => s_IF_PCin,
        iW => s_IF_PCWrite,
        iClk => iClk,
        iRst => iRst,
        oD => s_NextInstAddr);

	incAdder: adder_N generic map(N=>32) --adder that offsets for word align
	port map (
		iA =>s_NextInstAddr,
		iB => offset,
		iC => '0',
		oC => open, --at the moment don't care about running to the end of the text mem
		oZ => s_IF_incOut,
		oOvf => open);

	

  IMem: mem
      generic map(ADDR_WIDTH => ADDR_WIDTH,
                  DATA_WIDTH => N)
      port map(clk  => iCLK,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_Inst);

--cHazard avoidence------------------------------------------------------------------------------------------------

--	s_IF_flush <= iRST or s_flush;

--IF/ID

	RMUX: mux2t1_N
		generic map (N=>32)
	port map (i_S	=> s_EX_takecontrol,
			  i_D0	=> s_Inst,
			  i_D1  => x"00000000",
			  o_O	=> s_IF_realInst);

	RIF: Reg_IF
		port MAP(i_CLK	=> iCLK,
       			 i_RST	=> IRST,
       			 i_WE	=> s_IF_Write,--WB Reg write might need to be used in the future ONLY AS SIGNAL 
       			 i_PCNext => s_IF_incOut,--PC +4 form Fetch????
       			 i_Inst	=> s_IF_realInst,
				 i_flush => s_flush,
       			 o_PCNext => s_ID_PCpassthrough,	 -- THIS IS THE line out of PC+4 and should og right into RID
       			 o_Inst	=> s_ID_inst); --ALL of ID stage uses this

--------------------ID MODULES---------------------------------------------------------------------------------------------------------------

HDU: hazardDetectionUnit
		port MAP(i_ID_regRs   => s_ID_inst(25 downto 21),
				 i_ID_regRt   => s_ID_inst(20 downto 16),
				 i_EX_regRt   => s_EX_Rt,
				 i_EX_memRead => s_EX_conBus(4),
--				 i_EX_takeControl => s_EX_takeControl,
--				 i_clk        => iCLK,
				 o_PCWrite    => s_IF_PCWrite,
				 o_IFWrite    => s_IF_Write,
				 o_stall	  => s_stall);
--				 o_EXWrite      => s_EX_write,
--				 o_flush	  => s_flush);
				

CU : controlUnit
		port MAP(opcode		=> s_ID_inst(31 downto 26), -- thiese are the only 2 inputs to CU
       			 func		=> s_ID_inst(5 downto 0),--<-'
       			 aluSrc		=> s_aluSrc, 
      			 aluControl	=> s_ID_aluCon, 
      			 memToReg	=> s_mem2Reg,
      			 regToMem	=> s_ID_ConBus(2), 
       			 regWriteEn	=> s_ID_ConBus(5),
       			 regDst		=> s_regDst,
       			 branch		=> s_branch,
        		 jump		=> s_jump,
        		 jumpReg	=> s_jumpReg,
        		 lui		=> s_lui,-- need to go to mux as cont compare 0 is shamt and 1 is lui fix shift 16 the number not the amount of bits "10000"
			 	 extensionT	=> s_choose,
	       		 branchInv	=> s_Inv,-- to xor gate with zero then and whit s_branch these got to branchSEl
        		 HALT		=> s_ID_ConBus(11),
             	 JAL		=> s_JAL,
       			 PCtoReg	=> s_PC2Reg);
--controls
	s_ID_ConBus(0) <= s_aluSrc;
	s_ID_ConBus(1) <= s_regDst;
	s_ID_ConBus(3) <= s_branch;
	s_ID_ConBus(4) <= s_mem2Reg;
	s_ID_ConBus(6) <= s_lui;
	s_ID_ConBus(7) <= s_Inv;
	s_ID_ConBus(8) <= s_jump;
	s_ID_ConBus(9) <= s_jumpReg;
	s_ID_ConBus(10) <= s_JAL;

	--detect if a control flow instruction was decoded
	s_H_ID_control <= s_branch or s_jump or s_jumpReg;


	extend_ID : extenders 
		port map (i_s_z   => s_choose,
			  i_imm   => s_ID_inst(15 downto 0),
			  o_exten => s_ID_exten);


	s_RegWr <= s_WB_Con(5); --WB stage determines write enable for the register file
RF : regfile 
		port MAP(i_CLK   => not(iCLK),
				 i_RST   => iRST,
       		     i_WE    => s_RegWr, --RegWr
        	     i_1S    => s_ID_inst(25 downto 21),	--RS
			 	 i_2S    => s_ID_inst(20 downto 16),   	--RT                    
        	     i_S     => s_RegWrAddr,
        		 i_D     => s_RegWrData, 
      		     o_1Out  => s_ID_A,
		         o_2Out  => s_ID_B);


				 s_EX_flush <= iRST or not(s_EX_write);
			
			s_STOP <= s_stall or s_flush;
CMUX: mux2t1_N
		generic MAP (N=>12)
		port MAP(i_S	=> s_STOP,
				 i_D0	=> s_ID_ConBus,
				 i_D1	=> "000000000000",
				 o_O	=> s_ID_realConBus);  
	


	RID: Reg_ID
		port MAP(i_CLK		=> iCLK,
        	i_RST		=> iRST,
        	i_WE		=> '1',
        	i_PCNextID	=> s_ID_PCpassthrough, --this should got into an adder with PC+4
        	i_ReadData1ID	=> s_ID_A, -- will now be the name of the new Reg
			i_ReadData2ID	=> s_ID_B,
			i_SignExtendID	=> s_ID_exten,
			i_ID_inst	=> s_ID_inst,
			i_flush		=> s_flush,
			i_RsID      => s_ID_inst(25 downto 21),
			i_RtID		=> s_ID_inst(20 downto 16),
			i_RdID 		=> s_ID_inst(15 downto 11),
			i_regJumpTarget => s_ID_inst(25 downto 0),
			i_ALUOPID	=> s_ID_aluCon,
			i_ControlID	=> s_ID_realConBus,
 		    o_PCNextID	=> s_EX_PCout,--? goes to add but where
 		    o_ReadData1ID	=> s_EX_A,
			o_ReadData2ID	=> s_EX_B,
			o_SignExtendID	=> s_EX_exten,
			o_regJumpTarget => s_EX_jumpTarget,
			o_RsID      => s_EX_Rs,
			o_RtID		=> s_EX_Rt,
			o_RdID		=> s_EX_Rd,
			o_ALUOPID	=> s_EX_aluCon,
			o_ControlID	=> s_EX_conBus,
			o_EX_inst	=> s_EX_inst);  

-- EX FETCH MODULES -----------------------------------------------------------------------------------------------------

branchAdder: adder_N generic map(N=>32) --add the branch addr to the current addr after increament
    port map(
        iA => s_EX_PCout,
        iB => s_EX_exten(29 downto 0) & "00",
        iC => '0',
        oC => open, --at the moment do not care about addr overflow although it may be good in the future
        oZ => s_EX_branchOut,
        oOvf => open);

s_EX_jumpTargetFinal(31 downto 28) <= s_EX_PCout(31 downto 28);
s_EX_jumpTargetFinal(27 downto 2) <= s_EX_jumpTarget;
s_EX_jumpTargetFinal(1 downto 0) <= "00"; --builds final jump addr

s_H_EX_control <= s_EX_conbus(3) or s_EX_conbus(8) or s_EX_conbus(9);

jumpvsBranchMux: mux2t1_N generic map(N=>32)--select either the branch mux output or the jump addr to be written to the PC
    port map(
        i_S => s_EX_conBus(8),
        i_D0 => s_EX_branchOut,
        i_D1 => s_EX_jumpTargetFinal,
        o_O => s_EX_jMuxtoJrMux);
    
regJMux: mux2t1_N generic map(N=>32) -- setlect either output of previous mux or rs to jump
    port map(
        i_S => s_EX_conBus(9),
        i_D0 => s_EX_jMuxtoJrMux,
        i_D1 =>s_EX_stanfordALUInputA,
        o_O => s_EX_finalTarget);

s_EX_takeControl <= s_EX_conBus(8) or s_EX_conBus(9) or (s_EX_conBus(3) and (s_EX_conBus(7) xor s_EX_zero));
s_flush <= s_EX_takeControl;
--decide if the computed branch should be taken or not

--EX DATAPATH MODULES---------------------------------------------------------------------------------------------------------------------------------------
MuxRD : mux2t1_N		
		generic MAP (N=>5)
		port MAP(i_S	=> s_EX_conBus(1),	--RegDst
     		     i_D0	=> s_EX_Rt,
      		     i_D1	=> s_EX_Rd,
      		     o_O	=> s_EX_RegWrDstAddr); --goes to REX

MXLui : mux2t1_N
		generic MAP(N=>5)
		port MAP(i_S	=> s_EX_ConBus(6),
     		     i_D0	=> s_EX_exten(10 downto 6),
      		     i_D1	=> "10000",
      		     o_O	=> s_EX_shamt);

AC : ALUControl									
		port MAP(i_aluControl	=> s_EX_aluCon,-- This is OP		     
			 i_function	=> s_EX_exten(5 downto 0), -- This SHOULD be Function code?!?
			 o_aluBus	=> s_EX_aluop);

FMUXA: mux4t1 port map (i_S  => s_EX_ForwardA,
						i_D0 => s_EX_A,
						i_D1 => s_RegWrData,
						i_D2 => s_MEM_ALUOut,
						i_D3 => x"00000000",
						o_O  => s_EX_stanfordALUInputA);

FMUXB: mux4t1 port map (i_S  => s_EX_ForwardB,
						i_D0 => s_EX_B,
						i_D1 => s_RegWrData,
						i_D2 => s_MEM_ALUOut,
						i_D3 => s_EX_exten,
						o_O  => s_EX_stanfordALUInputB);


ALU1: ALU
		port MAP(i_A	=> s_EX_STanfoRDaLUinPuTa,		
        		 i_B	=> s_EX_sTANFordaluINpuTB,
         		 i_S	=> s_EX_aluop,
				 i_shamt=> s_EX_shamt,
       			 o_Out	=> s_EX_aluOut,
       			 o_Zero => s_EX_zero,
       			 o_OVfl => s_EX_tempOVF);

oALUOut<= s_EX_aluOut;

FU: forwardingUnit
		port MAP(i_EX_aluSrc => s_EX_conBus(0),
			     i_EX_regRs  => s_EX_Rs,
				 i_EX_regRt  => s_EX_Rt,
				 i_MEM_regRd  => s_MEM_WrReg,
				 i_WB_regRd => s_WB_WrRegTemp,
				 i_MEM_regWr  => s_MEM_Contemp(5),
				 i_WB_regWr => s_WB_Con(5),
				 o_ForwardA  => s_EX_ForwardA,
				 o_ForwardB  => s_EX_ForwardB,
				 o_ForwardC => s_EX_ForwardC);
	
dataMemMux: mux4t1 port map(
	i_S  => s_EX_ForwardC,
	i_D0 => s_EX_B,
	i_D1 => s_RegWrData,
	i_D2 => s_MEM_ALUOut,
	i_D3 => x"00000000",
	o_O  =>	s_EX_dataMem);
 
REX: Reg_EX
	port MAP(i_CLK			=> iCLK,
	         i_RST			=> iRST,
	         i_WE			=> '1',
		 	 i_PCpassEX	=> s_EX_PCout,
	         i_AluOutEX		=> s_EX_aluOut,
		 i_ReadData2EX		=> s_EX_dataMem,
		 i_WriteRegEX		=> s_EX_RegWrDstAddr,
		 i_ControlBusEX		=> s_EX_conBus,
		 i_ovfEX 			=> s_EX_tempOVF,
		 o_ovfMEM			=> s_MEM_ovfPass,
		 o_PCpassEX	=> s_MEM_PCpass,
	         o_AluOutEX		=> s_MEM_ALUOut,
		 o_ReadData2EX		=> s_MEM_B,
		 o_WriteRegEX		=> s_MEM_WrReg,
		 o_ControlBusEX		=> s_MEM_Contemp);

-----------MEM-----------------------------------------------------------

	s_DMemWr <= s_MEM_Contemp(2);

 DMem: mem
 generic map(ADDR_WIDTH => ADDR_WIDTH,
			 DATA_WIDTH => N)
 port map(clk  => iCLK,
		  addr => s_DMemAddr(11 downto 2),
		  data => s_DMemData,
		  we   => s_DMemWr,
		  q    => s_DMemOut);

s_DMemAddr <= s_MEM_ALUOut;
s_DMemData <= s_MEM_B;

PCMUXMEM: mux2t1_N
		port MAP(i_S	=> s_MEM_Contemp(10),	
					i_D0	=> s_MEM_ALUOut,		
					i_D1	=> s_MEM_PCpass,
					o_O	=> s_MEM_PCmux);

RMEM: Reg_MEM
	port MAP(i_CLK	=> iCLK,
        i_RST		=> iRST,
        i_WE		=> '1',
	i_ReadDataMEM	=> s_DMemOut,
        i_WBAlt	=> s_MEM_PCmux,
	i_WriteRegMEM	=> s_MEM_WrReg,
	i_ControlBusMEM	=> s_MEM_Contemp,
	i_ovfMEM		=> s_MEM_ovfPass,	
	o_ovfWB			=> s_WB_ovfPass,
	o_ReadDataMEM	=> s_WB_ReadData,
	o_WBAlt	=> s_WB_ALUOutMEM,
	o_WriteRegMEM	=> s_WB_WrRegTemp,
	o_ControlBusMEM	=> s_WB_Con); 

----------- WB -------------------------------------------------------------

	MUXJAL: mux2t1_N
	generic MAP (N=>5)
	  port MAP(i_S	=> s_WB_Con(10),	
				i_D0	=> s_WB_WrRegTemp,		
				 i_D1	=> "11111",
				 o_O	=> s_RegWrAddr);

			   
	

muM: mux2t1_N port map (i_S          => s_WB_Con(4),--Mem2Reg
     			  	i_D0         => s_WB_ALUOutMEM,
      			  	i_D1         => s_WB_ReadData,
      			  	o_O          => s_RegWrData);	--goes to WrData

		--				s_RegWr <= s_WB_CON(5);

	s_RegWr <= s_WB_Con(5);
	s_Halt <= s_WB_Con(11);

	s_Ovfl <= s_WB_ovfPass and (not s_WB_Con(3));


 end structure;
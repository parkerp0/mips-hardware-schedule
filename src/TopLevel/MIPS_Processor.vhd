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

 component fetchModule
	port(
        jumpAddr: in std_logic_vector(25 downto 0);
        branchAddr: in std_logic_vector(15 downto 0); --offset address for adding to the branch
        jr: in std_logic_vector(31 downto 0); --for writing a register into PC
        --both branch and jump addr will be implicitly sll 2 to complete mem align
        branchSel: in std_logic; 
        --in current design and gate with zero output of alu is not internal to the fetch logic
        jumpSel: in std_logic; --0= other 1= use jump
        jrSel: in std_logic; -- 0= other 1= use register for pc
        iClk: in std_logic;
        iRst: in std_logic;
        i_W: in std_logic;
        pcOut: out std_logic_vector(31 downto 0);--for IMEM
        pcOutInc: out std_logic_vector(31 downto 0);--JAL instruction support also needed
        nextInstAddr: out std_logic_vector(31 downto 0));
        --debug port for reading the state easily on a testbench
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
       o_PCNext     : out std_logic_vector((N/2)-1 downto 0);   
       o_Inst	    : out std_logic_vector(N-1 downto N/2));
	end component;
	
component Reg_ID
	port(i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
--DataPath 
        i_PCNextID	  : in std_logic_vector(31 downto 0);  --PC +4
        i_ReadData1ID       : in std_logic_vector(63 downto 32);   	--Read data 1
	i_ReadData2ID       : in std_logic_vector(95 downto 64); 		--Read Data 2
	i_SignExtendID      : in std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
	i_RtID	          : in std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	i_RdID              : in std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
--Control Signals
	i_ALUOPID	   : in std_logic_vector(141 downto 138);
	i_ControlID        : in std_logic_vector(149 downto 142);  
	

--DataPath OUTPUT

        o_PCNextID	  : out std_logic_vector(31 downto 0);  	--PC +4
        o_ReadData1ID       : out std_logic_vector(63 downto 32);   	--Read data 1
	o_ReadData2ID       : out std_logic_vector(95 downto 64); 	--Read Data 2
	o_SignExtendID      : out std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
	o_RtID	          : out std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
	o_RdID              : out std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
--Control Signals
	o_ALUOPID	   : out std_logic_vector(141 downto 138);
	o_ControlID        : out std_logic_vector(149 downto 142));  

	end component;

component Reg_EX
	port(i_CLK        : in std_logic;                          -- Clock input
        i_RST        : in std_logic;                          -- Reset input
        i_WE         : in std_logic;                          -- Write enable input
	i_BranchTargetEX	  : in std_logic_vector(31 downto 0);  --Brench target
        i_AluOutEX      : in std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
	i_ReadData2EX       : in std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
	i_WriteRegEX       : in std_logic_vector(100 downto 96);	--Write Reg
	i_ControlBusEX       : in std_logic_vector(105 downto 101);	--All std logic in a bus 
	o_BranchTargetEX	  : out std_logic_vector(31 downto 0);  --Brench target
        o_AluOutEX      : out std_logic_vector(63 downto 32);   	--Output of ALU (ALU resualt
	o_ReadData2EX       : out std_logic_vector(95 downto 64);	--Read data 2 EXfrom ID
	o_WriteRegEX       : out std_logic_vector(100 downto 96);	--Write Reg
	o_ControlBusEX       : out std_logic_vector(105 downto 101));	--All std logic in a bus 
	end component;

component Reg_MEM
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
	end component;

  signal s_A  : std_logic_vector(N-1 downto 0);
  signal s_B  : std_logic_vector(N-1 downto 0);
  signal s_choose	: std_logic;
  signal s_exten	: std_logic_VECTOR(N-1 downto 0);
  signal s_aluSrc	: std_logic;
  signal s_ALM		: std_logic_VECTOR(N-1 downto 0);
  signal s_aluCon	: std_logic_VECTOR(3 downto 0);
  signal s_aluop	: std_logic_VECTOR(3 downto 0);
  signal s_Inv		: std_logic;
  signal s_branch	: std_logic;
  signal s_Zero		: std_logic;
  signal s_DoBranch	: std_logic;
  signal s_Mem2Reg	: std_logic;
  signal s_WrData	: std_logic_VECTOR(N-1 downto 0);
  signal s_regDst	: std_logic;
  signal s_jump		: std_logic;
  signal s_jumpReg	: std_logic;
  signal s_lui		: std_logic;
  signal s_PC2Reg	: std_logic;
  signal s_PcOut	: std_logic_VECTOR(N-1 downto 0);
  signal s_shamt	: std_logic_vector(4 downto 0); 
  signal s_aluOut	: std_logic_VECTOR(N-1 downto 0);
  signal s_JAL : std_logic;
  signal s_RegWrDestAddr: std_logic_vector(4 downto 0);
  signal s_tempOVF: std_logic;
--multicycle signals
 signal s_InstIF	: std_logic_VECTOR(N-1 downto 0);
 signal s_PCOutIF	: std_logic_VECTOR(N-1 downto 0);
 signal s_ConBus	: std_logic_VECTOR(7 downto 0);
 signal s_WrRegTempMEM	: std_logic_VECTOR(4 downto 0);
 signal s_WrRegMEM	: std_logic_VECTOR(4 downto 0);
 signal s_WrDataTempWB	: std_logic_VECTOR(N-1 downto 0);
 signal s_WrDataWB	: std_logic_VECTOR(N-1 downto 0);
 signal s_ConWB		: std_logic_VECTOR(1 downto 0);
 signal s_AID		: std_logic_VECTOR(N-1 downto 0);
 signal s_BID		: std_logic_VECTOR(N-1 downto 0);
 signal s_extenID	: std_logic_VECTOR(N-1 downto 0);
 signal s_Rt		: std_logic_VECTOR(4 downto 0);
 signal s_Rd		: std_logic_VECTOR(4 downto 0);
 signal s_aluConID	: std_logic_VECTOR(3 downto 0);
 signal s_RegWrDstAddr	: std_logic_VECTOR(4 downto 0);
 signal s_ConEX		: std_logic_VECTOR(4 downto 0);
 signal s_ConMEM	: std_logic_VECTOR(1 downto 0);
 signal s_ALUOutEX	: std_logic_VECTOR(N-1 downto 0);
 signal s_BEX		: std_logic_VECTOR(N-1 downto 0);
 signal s_WrRegEX	: std_logic_VECTOR(4 downto 0);
 signal s_ReadDataMEM	: std_logic_VECTOR(N-1 downto 0);
 signal s_ConID		: std_logic_VECTOR(7 downto 0);
 signal s_PcOutID	: std_logic_VECTOR(N-1 downto 0);
 signal s_BrchTarEX	: std_logic_VECTOR(N-1 downto 0);
 signal s_ContempMEM	: std_logic_VECTOR(4 downto 0);
 signal s_ALUOutMEM	: std_logic_VECTOR(N-1 downto 0);
 signal s_PCsrc		: std_logic;


begin
 
  -- TODO: This is required to be your final input to your instruction memory. This provides a feasible method to externally load the memory module which means that the synthesis tool must assume it knows nothing about the values stored in the instruction memory. If this is not included, much, if not all of the design is optimized out because the synthesis tool will believe the memory to be all zeros.
  with iInstLd select
    s_IMemAddr <= s_NextInstAddr when '0',
      iInstAddr when others;

  IMem: mem
      generic map(ADDR_WIDTH => ADDR_WIDTH,
                  DATA_WIDTH => N)
      port map(clk  => iCLK,
             addr => s_IMemAddr(11 downto 2),
             data => iInstExt,
             we   => iInstLd,
             q    => s_InstIF);
  
  
  DMem: mem
    generic map(ADDR_WIDTH => ADDR_WIDTH,
                DATA_WIDTH => N)
    port map(clk  => iCLK,
             addr => s_DMemAddr(11 downto 2),
             data => s_DMemData,
             we   => s_DMemWr,
             q    => s_DMemOut);


	
	
	


	FM : fetchModule
		port MAP(jumpAddr	=> s_Inst(25 downto 0),
        		 branchAddr	=> s_Inst(15 downto 0),
        		 jr		=> s_A,
        		 branchSel	=> s_DoBranch, --I dont think that this is right and would be from a diffrent inst
        		 jumpSel	=> s_jump,
        		 jrSel		=> s_jumpReg,
             		 i_W	        => '1',
        		 pcOut		=> s_NextInstAddr,
			 iCLK		=> iCLK,
			 iRST		=> iRST,
			 pcOutInc	=> s_PcOut, --goes to RIF also on MUX to WrData in REG
			 nextInstAddr   => open);--to wrdata);

--imem
	RIF: Reg_IF
		port MAP(i_CLK	=> iCLK,
       			 i_RST	=> iRST,
       			 i_WE	=> '1',--WB Reg write might need to be used in the future ONLY AS SIGNAL 
       			 i_PCNext => s_PcOut,--PC +4 form Fetch????
       			 i_Inst	=> s_Inst,
       			 o_PCNext => s_PcOutIF,	 -- THIS IS THE line out of PC+4 and should og right into RID
       			 o_Inst	=> s_InstIF); --ALL past fetch use this.

-------------------------------------------------------------------------------------------------------------------------------------

CU : controlUnit
		port MAP(opcode		=> s_InstIF(31 downto 26), -- thiese are the only 2 inputs to CU
       			 func		=> s_InstIF(5 downto 0),--<-'
       			 aluSrc		=> s_aluSrc, 
      			 aluControl	=> s_aluCon, 
      			 memToReg	=> s_mem2Reg,
      			 regToMem	=> s_DMemWr, 
       			 regWriteEn	=> s_RegWr,
       			 regDst		=> s_regDst,
       			 branch		=> s_branch,
        		 jump		=> s_jump,
        		 jumpReg	=> s_jumpReg,
        		 lui		=> s_lui,-- need to go to mux as cont compare 0 is shamt and 1 is lui fix shift 16 the number not the amount of bits "10000"
			 extensionT	=> s_choose,
	       		 branchInv	=> s_Inv,-- to xor gate with zero then and whit s_branch these got to branchSEl
        		 HALT		=> s_Halt,
             		 JAL		=> s_JAL,
       			 PCtoReg	=> s_PC2Reg);
--controls
		s_ConBus(0) <= s_aluSrc;
		s_ConBus(1) <= s_regDst;
		s_ConBus(2) <= s_DMemWr;
		s_ConBus(3) <= s_branch;
		s_ConBus(4) <= s_mem2Reg;
		s_ConBus(5) <= s_RegWr;
		s_ConBus(6) <= s_lui;
		s_ConBus(7) <= s_Inv;


EX : extenders 
		port map (i_s_z   => s_choose,--????
			  i_imm   => s_InstIF(15 downto 0),
			  o_exten => s_exten);


 MUXJAL: mux2t1_N
  	generic MAP (N=>5)
		port MAP(i_S	=> s_JAL,	
     		     i_D0	=> s_WrRegTempMEM,		
      		     i_D1	=> "11111",
      		     o_O	=> s_WrRegMEM);
MUXWR: mux2t1_N
		port MAP(i_S	=> s_PC2Reg,	
     		     i_D0	=> s_WrDataTempWB,		
      		     i_D1	=> s_PcOut,
      		     o_O	=> s_WrDataWB);


RF : regfile 
		port MAP(i_CLK   => iCLK,
			 i_RST   => iRST,
       		         i_WE    => s_ConWB(0), --RegWr
        	         i_1S    => s_InstIF(25 downto 21),	--RS
			 i_2S    => s_InstIF(20 downto 16),   	--RT                    
        	         i_S     => s_WrRegMEM,
        		 i_D     => s_WrDataWB, 
      		         o_1Out  => s_A,
		         o_2Out  => s_B);


	RID: Reg_ID
		port MAP(i_CLK		=> iCLK,
        		i_RST		=> iRST,
        		i_WE		=> '1',
        		i_PCNextID	=> s_PcOutIF, --this should got into an adder with PC+4
        		i_ReadData1ID	=> s_A, -- will now be the name of the new Reg
			i_ReadData2ID	=> s_B,
			i_SignExtendID	=> s_exten,
			i_RtID		=> s_InstIF(20 downto 16),
			i_RdID 		=> s_InstIF(15 downto 11),
			i_ALUOPID	=> s_aluCon,
			i_ControlID	=> s_ConBus,
 		        o_PCNextID	=> s_PcOutID,--? goes to add but where
 		        o_ReadData1ID	=> s_AID,
			o_ReadData2ID	=> s_BID,
			o_SignExtendID	=> s_extenID,
			o_RtID		=> s_Rt,
			o_RdID		=> s_Rd,
			o_ALUOPID	=> s_aluConID,
			o_ControlID	=> s_ConID);  

-----------------------------------------------------------------------------------------------------------------------------------------
MuxRD : mux2t1_N		
		generic MAP (N=>5)
		port MAP(i_S	=> s_ConID(1),	--RegDst
     		     i_D0	=> s_Rt,
      		     i_D1	=> s_Rd,
      		     o_O	=> s_RegWrDstAddr); --goes to REX

MXLui : mux2t1_N
		generic MAP(N=>5)
		port MAP(i_S	=> s_ConBus(6),
     		     i_D0	=> s_extenID(10 downto 6),
      		     i_D1	=> "10000",
      		     o_O	=> s_shamt);

AC : ALUControl									
		port MAP(i_aluControl	=> s_aluConID,-- This is OP		     
			 i_function	=> s_extenID(5 downto 0), -- This SHOULD be Function code?!?
			 o_aluBus	=> s_aluop);

ALM : mux2t1_N port map (i_S	=> s_ConID(0), --AluSrc
     			  	i_D0	=> s_BID,	
      			  	i_D1	=> s_extenID,
      			  	o_O	=> s_ALM);

ALU1: ALU
		port MAP(i_A	=> s_AID,		
        		 i_B	=> s_ALM,
         		 i_S	=> s_aluop,
			 i_shamt=> s_shamt,
       			 o_Out	=> s_aluOut,
       			 o_Zero => s_Zero, -- s_ConEX(4)
       			 o_OVfl => s_tempOVF);

s_DoBranch <= ((s_ConID(7) xor s_Zero) and s_ConID(3));
oALUOut<= s_aluOut;
s_Ovfl <= s_tempOVF and (not s_ConID(3));


--need to shift left then add s_PcOutID and (s_extenID SHIFT BY TWO FIRST) the output of ADD Should be s_PCOutID which goes into reg EX

	s_ConEX(0) <= s_ConID(2);
	s_ConEX(1) <= s_ConID(3);
	s_ConEX(2) <= s_ConID(4);
	s_ConEX(3) <= s_ConID(5);
	s_ConEX(4) <= s_Zero;
 
REX: Reg_EX
	port MAP(i_CLK			=> iCLK,
	         i_RST			=> iRST,
	         i_WE			=> '1',
		 i_BranchTargetEX	=> s_PCOutID,
	         i_AluOutEX		=> s_AluOut,
		 i_ReadData2EX		=> s_BID,
		 i_WriteRegEX		=> s_RegWrDstAddr,
		 i_ControlBusEX		=> s_ConEX,
		 o_BranchTargetEX	=> s_BrchTarEX,
	         o_AluOutEX		=> s_AluOutEX,
		 o_ReadData2EX		=> s_BEX,
		 o_WriteRegEX		=> s_WrRegEX,
		 o_ControlBusEX		=> s_ContempMEM);

 s_PCsrc <= s_ContempMEM(4) AND s_ContempMEM(1);
--control signal update
	s_ConMEM(0) <= s_ContempMEM(3);
	s_ConMEM(1) <= s_ContempMEM(2);

s_DMemAddr <= s_ALUOutEX;
s_DMemData <= s_BEX;
--DMEM

RMEM: Reg_MEM
	port MAP(i_CLK	=> iCLK,
        i_RST		=> iRST,
        i_WE		=> '1',
	i_ReadDataMEM	=> s_DMemOut,
        i_AluOutMEM	=> s_AluOutEX,
	i_WriteRegMEM	=> s_WrRegEX,
	i_ControlBusMEM	=> s_ConMEM,
	o_ReadDataMEM	=> s_ReadDataMEM,
        o_AluOutMEM	=> s_ALUOutMEM,
	o_WriteRegMEM	=> s_WrRegTempMEM,
	o_ControlBusMEM	=> s_ConWB); 

muM: mux2t1_N port map (        i_S          => s_ConWB(1),--Mem2Reg
     			  	i_D0         => s_ALUOutMEM,
      			  	i_D1         => s_ReadDataMEM,
      			  	o_O          => s_WrDataTempWB);	--goes to WrData


 end structure;
library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_pipelineRegisters is
    generic(gCLK_HPER : time := 10 ns);
end tb_pipelineRegisters;

architecture behavioral of tb_pipelineRegisters is

    component Reg_IF is
        generic(N : integer := 64); 
        port(i_CLK        : in std_logic;                          -- Clock input
             i_RST        : in std_logic;                          -- Reset input
             i_WE         : in std_logic;                          -- Write enable input
             i_PCNext     : in std_logic_vector((N/2)-1 downto 0);  -- lower 32 bits 31-0
             i_Inst       : in std_logic_vector(N-1 downto N/2);   --upper 32 bits 63-32
             i_flush      : in std_logic;
             o_PCNext     : out std_logic_vector((N/2)-1 downto 0);   
             o_Inst	      : out std_logic_vector(N-1 downto N/2));
      
      end component;

      component Reg_ID is
        --generic(N : integer := 131); 
        port( i_CLK        : in std_logic;                          -- Clock input
              i_RST        : in std_logic;                          -- Reset input
              i_WE         : in std_logic;    
              i_PCNextID	  : in std_logic_vector(31 downto 0);  --PC +4
              i_ReadData1ID       : in std_logic_vector(63 downto 32);   	--Read data 1
              i_ReadData2ID       : in std_logic_vector(95 downto 64); 		--Read Data 2
              i_SignExtendID      : in std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
              i_RsID            : in std_logic_vector(4 downto 0);
              i_RtID	          : in std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
              i_RdID              : in std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
              i_RegJumpTarget : in std_logic_vector(25 downto 0);
              i_ALUOPID	   : in std_logic_vector(141 downto 138);
              i_ControlID        : in std_logic_vector(153 downto 142);  
              i_flush  : in std_logic;
              i_ID_inst     : in std_logic_vector (31 downto 0);
              o_PCNextID	  : out std_logic_vector(31 downto 0);  	--PC +4
              o_ReadData1ID       : out std_logic_vector(63 downto 32);   	--Read data 1
              o_ReadData2ID       : out std_logic_vector(95 downto 64); 	--Read Data 2
              o_SignExtendID      : out std_logic_vector(127 downto 96); 	--instr[15-0]>sign extend- immvalue
              o_RsID            : out std_logic_vector(4 downto 0);
              o_RtID	          : out std_logic_vector(132 downto 128); 	--instr[20-16] -Rt
              o_RdID              : out std_logic_vector(137 downto 133); 	--instr[15-11] -Rd
              o_RegJumpTarget : out std_logic_vector(25 downto 0);
              o_ALUOPID	   : out std_logic_vector(141 downto 138);
              o_ControlID        : out std_logic_vector(153 downto 142);
              o_EX_inst       : out std_logic_vector(31 downto 0));  
      
      end component;

      component Reg_EX is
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
      
      end component;

      component Reg_MEM is
        --generic(N : integer := 64); 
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

      constant CLK_PER: time := gCLK_HPER * 2;

      signal s_CLK : std_logic;
      signal s_RST : std_logic;
      signal s_WE : std_logic;
      signal s_flush : std_logic;
      signal s_IF_PCNext : std_logic_vector(31 downto 0);
      signal s_IF_INST : std_logic_vector(31 downto 0);
      signal s_ID_conBus : std_logic_vector(11 downto 0);
      signal s_ID_PCNext : std_logic_vector(31 downto 0);
      signal s_ID_INST : std_logic_vector(31 downto 0);
      signal s_EX_conBus : std_logic_vector(11 downto 0);
      signal s_EX_PCNext : std_logic_vector(31 downto 0);
      signal s_EX_INST : std_logic_vector(31 downto 0);
      signal s_EX_RS : std_logic_vector(4 downto 0);
      signal s_EX_RT : std_logic_vector(4 downto 0);
      signal s_EX_RD : std_logic_vector(4 downto 0);
      signal s_MEM_conBus : std_logic_vector(11 downto 0);
      signal s_MEM_PCNext  : std_logic_vector(31 downto 0);
      signal s_MEM_INST : std_logic_vector(31 downto 0);
      signal s_WB_conBus : std_logic_vector(11 downto 0);
      signal s_WB_INST : std_logic_vector(31 downto 0);
      signal s_WB_PCNext : std_logic_vector(31 downto 0);



begin

    DUT0: Reg_IF generic map(N =>64)
        port map(
        i_CLK => s_CLK,
        i_RST => s_RST,
        i_WE => s_WE,
        i_PCNext => s_IF_PCNext,
        i_Inst => s_IF_Inst,
        i_flush => s_flush,
        o_PCNext => s_ID_PCNext,
        o_Inst => s_ID_INST);

    DUT1: Reg_ID port map(
        i_CLK => s_CLK,
        i_RST => s_RST,
        i_WE => s_WE,
        i_PCNextID => s_ID_PCNext,
        i_ReadData1ID => x"00000000",
        i_ReadData2ID => x"00000000",
        i_SignExtendID => x"00000000",
        i_RsID => s_ID_INST(25 downto 21),
        i_RtID => s_ID_INST(20 downto 16),
        i_RdID => s_ID_INST(15 downto 11),
        i_RegJumpTarget => "00000000000000000000000000",
        i_ALUOPID => "0000",
        i_ControlID => s_ID_conBus,
        i_flush => s_flush,
        i_ID_inst => s_ID_PCNext,
        o_PCNextID => s_EX_PCNext,
        o_ReadData1ID => open,
        o_ReadData2ID => open,
        o_SignExtendID => open,
        o_RsID => s_EX_RS,
        o_RtID => s_EX_RT,
        o_RdID => s_EX_RD,
        o_RegJumpTarget => open,
        o_ALUOPID => open,
        o_ControlID => s_EX_conBus,
        o_EX_inst => s_EX_INST);

    DUT2: Reg_EX port map(
        i_CLK => s_CLK,
        i_RST => s_RST,
        i_WE => s_WE,
        i_PCpassEX => s_EX_PCNext,
        i_AluOutEX => s_EX_INST,
        i_ReadData2EX => x"00000000",
        i_WriteRegEX => "00000",
        i_ControlBusEX => s_EX_conBus,
        i_ovfEX => '0',
        o_ovfMEM => open,
        o_PCpassEX => s_MEM_PCNext,
        o_AluOutEX => s_MEM_INST,
        o_ReadData2EX => open,
        o_WriteRegEX => open,
        o_ControlBusEX => s_MEM_conBus);

    DUT3: Reg_MEM port map(
        i_CLK => s_CLK,
        i_RST => s_RST,
        i_WE => s_WE,
        i_ReadDataMEM => s_MEM_INST,
        i_WBAlt => s_MEM_PCNext,
        i_WriteRegMEM => "00000",
        i_ControlBusMEM => s_MEM_conBus,
        i_ovfMEM => '0',
        o_ovfWB => open,
        o_ReadDataMEM => s_WB_INST,
        o_WBAlt => s_WB_PCNext,
        o_WriteRegMEM => open,
        o_ControlBusMEM => s_WB_conBus);




    clkProcess: process begin
        s_CLK <= '0';
        wait for gCLK_HPER;
        s_CLK <= '1';
        wait for gCLK_HPER;
    end process;

    TB:process begin

        s_IF_PCNext <= x"00000000";
        s_IF_INST <=  x"00000000";
        s_ID_conBus <= x"000";

        s_WE <= '1';
        s_flush <= '0';
        s_RST <= '1';
        wait for CLK_PER;
        s_RST <= '0';
        wait for CLK_PER;--reset

        s_IF_PCNext <= x"0F0F0F0F";
        s_IF_INST <=  x"F0F0F0F0";
        wait for CLK_PER;
        s_IF_PCNext <= x"00000000";
        s_IF_INST <= x"00000000";
        s_ID_conBus <= x"FFF";
        wait for CLK_PER;
        s_ID_conBus <= x"000";
        wait for CLK_PER * 3; --show propigation

        s_IF_PCNext <= x"FFFFFFFF";
        s_IF_INST <=  x"FFFFFFFF";
        s_ID_conBus <= x"FFF";
        wait for CLK_PER * 5;
        s_flush <= '1';
        wait for CLK_PER;
        s_flush <= '0'; -- show flush
        wait for CLK_PER * 3;
        s_WE <= '0';
        wait for CLK_PER * 3;
        s_WE <= '1'; -- show stall

    end process;



end behavioral;
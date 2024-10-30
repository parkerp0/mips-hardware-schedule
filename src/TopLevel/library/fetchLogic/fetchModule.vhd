library IEEE;
use IEEE.std_logic_1164.all;

entity fetchModule is
    port(
        i_W: in std_logic; --YOU FORGOT TO FUCKING PUT A WRITE SIGNAL TO YOUR REGISTER --it's fixed at one you muppet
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
        pcOut: out std_logic_vector(31 downto 0);--for IMEM
        pcOutInc: out std_logic_vector(31 downto 0);--JAL instruction support also needed
        nextInstAddr: out std_logic_vector(31 downto 0)
        --debug port for reading the state easily on a testbench
    );
end fetchModule;

architecture structural of fetchModule is 

    component reg_N is
    generic(N : integer := 32);
    port(iD : in std_logic_vector(N-1 downto 0);
         iW : in std_logic;
         iClk : in std_logic;
         iRst : in std_logic;
         oD : out std_logic_vector(N-1 downto 0));
    end component;

    component mux2t1_N is
    generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
    port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(N-1 downto 0);
       i_D1         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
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
    -- component sll2 is --should allow for a shift left 2 plus a zero extension in a single move 
    -- generic(N: integer := 30);
    -- port(
    --     iD: in std_logic_vector(N-1 downto 0);
    --     oD: out std_logic_vector(31 downto 0));
    -- end component;

    component extenders is
    port(i_s_z    : in  std_logic;
       i_imm    : in  std_logic_vector(15 downto 0);                        
       o_exten  : out std_logic_vector(31 downto 0));
    end component;

    constant offset : std_logic_vector := x"00000004";
    signal PCpipe,PCin,incOut,jumpOut,muxPipe,branchOut,sllPipeB,sllPipeJ,regJump: std_logic_vector(31 downto 0);
    
begin

    pcReg: reg_N generic map(N=>32)--PC reg
    port map(
        iD => PCin,
        iW => i_W,
        iClk => iClk,
        iRst => iRst,
        oD => PCpipe);

    PCout <= PCpipe;
    pcOutInc <= incOut;

    incAdder: adder_N generic map(N=>32) --adder that offsets for word align
    port map (
        iA =>PCpipe,
        iB => offset,
        iC => '0',
        oC => open, --at the moment don't care about running to the end of the text mem
        oZ => incOut,
        oOvf => open);

    -- textMem: mem --text mem segement to store the program
    -- generic map(
    --     DATA_WIDTH => 32,
    --     ADDR_WIDTH => 10)--setting addr width to 32 causes a No index value in -1 downto 0 
    -- port map(
    --     clk => clk,
    --     addr => PCpipe(11 downto 2),
    --     data => iData, 
    --     we => iWen,
    --     q => instruction);

    sll2ForReal: process(branchAddr) 
	begin
		if branchAddr(15) ='1' then
			sllPipeB <= "11111111111111" & branchAddr & "00";
		else 
			sllPipeB <= "00000000000000" & branchAddr & "00";
		end if;
     end process;


    branchAdder: adder_N generic map(N=>32) --add the branch addr to the current addr after increament
    port map(
        iA => incOut,
        iB => sllPipeB,
        iC => '0',
        oC => open, --at the moment do not care about addr overflow although it may be good in the future
        oZ => branchOut,
        oOvf => open);
    
    branchMux: mux2t1_N generic map(N =>32)--select if the pc will be updated with branchAddr or inc Addr
    port map(
        i_S => branchSel,
        i_D0 => incOut, --program runs as normal  0
        i_D1 => branchOut, --program branches     1
        o_O => muxPipe);
    
    -- jumpSll: sll2 generic map(N=>26)--get correct bit alignment coming into the jump Addr creation, could maybe done in dataflow to simplify
    -- port map(
    --     iD => jumpAddr,
    --     oD=> sllPipeJ);

    jumpOut(31 downto 28) <= incOut(31 downto 28);-- explicitly define which bits carry from previous instruction
    jumpOut(27 downto 2) <= jumpAddr(25 downto 0);-- the rest come from the jAddr - shift and pad has already happened 
    jumpOut(1 downto 0) <= "00";

    jumpMux: mux2t1_N generic map(N=>32)--select either the branch mux output or the jump addr to be written to the PC
    port map(
        i_S => jumpSel,
        i_D0 => muxPipe,
        i_D1 => jumpOut,
        o_O => regJump);
    
    regJMux: mux2t1_N generic map(N=>32)
    port map(
        i_S => jrSel,
        i_D0 => regJump,
        i_D1 =>jr,
        o_O => PCin);

    nextInstAddr <= PCin;

end structural;
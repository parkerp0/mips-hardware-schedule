-- Will Roepsch
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- ALU.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: does all of the logic for the regiester intructions
--      ________________________________
--	|add	| 0000 |addu	| 0001 |
--	|sub	| 0010 |subu	| 0011 |
--	|slt	| 0100 |sll		| 0101 |
--	|sra	| 0110 |srl		| 0111 |
--	|or		| 1000 |and		| 1001 |
--	|nor	| 1010 |xor		| 1011 |
--	|	    | 1100 |		| 1101 |
--  |		| 1110 |		| 1111 |
--      ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- listed above is the list of codes that will come out of the alu control and is the cammands we can run
--
-- NOTE
-- 10/13/24 by Will Roepsch:.
-------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; 

entity ALU is
    port(
        i_A     : in std_logic_vector(31 downto 0);
        i_B     : in std_logic_vector(31 downto 0);
        i_shamt : in std_logic_vector(4 downto 0);
        i_S     : in std_logic_vector(3 downto 0);
        o_Out   : out std_logic_vector(31 downto 0);
        o_Zero   : out std_logic;
        o_OVfl  : out std_logic
    ); 
end entity ALU;

architecture Struct of ALU is

    component adderSub_N is
    generic(N : integer := 32);
    port(
        iA : in std_logic_vector(N-1 downto 0);
        iB : in std_logic_vector(N-1 downto 0);
        iSel : in std_logic;
        oC : out std_logic;
        oZ : out std_logic_vector(N-1 downto 0);
        oOvf : out std_logic);
    end component;

    component barrelShifter is
        generic (N : integer := 32);
        port(i_D       : in std_logic_vector(31 downto 0);   -- Data input
       i_SH      : in std_logic_vector(4 downto 0);     -- Shift amount, "01001" shifts by 9
       i_dir     : in std_logic;                        -- 0 is right, 1 is left
       i_type    : in std_logic;                        -- 0 is logical, 1 is arithmetic
       o_Q       : out std_logic_vector(31 downto 0));
    end component;

    component mux2t1_N is
    generic(N : integer := 16); -- Generic of type integer for input/output data width. Default value is 32.
    port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(N-1 downto 0);
       i_D1         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
    end component;

    signal adderOut, shiftOut, andOut, orOut, xorOut, norOut : std_logic_vector(31 downto 0);
    signal mux0Out, mux1Out, mux2Out, mux3Out, mux4Out,sltpipe : std_logic_vector(31 downto 0);
    signal dirSig, typeSig : std_logic;
    signal slt : std_logic;
    signal overflow: std_logic;
    signal vhdlIsStupid: std_logic;
begin

    Adder: adderSub_N generic map(N => 32)
    port map(
        iA => i_A,
        iB => i_B,
        iSel => vhdlIsStupid,
        oC => open,
        oZ => adderOut,
        oOvf =>overflow);

    vhdlIsStupid <= i_S(1) or slt;

    o_OVfl <= overflow and not i_S(0) and not i_S(3) and not i_S(2); 
    --set ovf flag if cOut and last bit of adder out are 1 and if the operation is marked as signed instead of unsigned 

    dirSig <= not i_S(1);
    typeSig <= not i_S(0);

    shifter: barrelShifter
    generic map(N => 32)
    port map(
        i_D => i_B,--shifts run off of rt not  --maybe
        i_SH => i_shamt,
        i_dir => dirSig,
        i_type => typeSig,
        o_Q => shiftOut);

    andOut <= i_A and i_B;
    orOut <= i_A or I_B;
    xorOut <= i_A xor I_B;
    norOut <= i_A nor I_B;

    mux0: mux2t1_N generic map(N => 32)
    port map(
        i_s => i_S(0),
        i_D0 => orOut,
        i_D1 => andOut,
        o_O => mux0Out);

    mux1: mux2t1_N generic map(N => 32)
    port map(
        i_s => i_S(0),
        i_D0 => norOut,
        i_D1 => xorOut,
        o_O => mux1Out);

    mux2: mux2t1_N generic map(N => 32)
    port map(
        i_s => i_S(1),
        i_D0 => mux0Out,
        i_D1 => mux1Out,
        o_O => mux2Out);

    mux3: mux2t1_N generic map(N => 32)
    port map(
        i_s => i_S(2),
        i_D0 => adderOut,
        i_D1 => ShiftOut,
        o_O => mux3Out);

    mux4: mux2t1_N generic map(N => 32)
    port map(
        i_s => i_S(3),
        i_D0 => mux3Out,
        i_D1 => mux2Out,
        o_O => mux4Out);

    mux5: mux2t1_N generic map(N => 32)
    port map(
        i_s => slt,
        i_D0 => mux4Out,
        i_D1 => sltpipe,
        o_O => o_Out);

    flag0: process(adderOut)
    begin
        o_zero <= '0'; 
        if(adderOut = x"00000000") then 
        o_zero <= '1';
        end if;
    end process;

    sltProc: process(i_s,adderOut)
    begin
        if(i_s = "0100") then
            slt <= '1';
            if(adderOut(31) = '1') then
                sltpipe <= x"00000001";
            else    
                sltpipe <= x"00000000";
            end if;
        else
            slt<= '0';
            sltpipe <= x"00000000";
        end if;
    end process;


end architecture Struct;

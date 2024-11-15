--n bit wide register
library ieee;
use ieee.std_logic_1164.all;

entity reg_N is
    generic(N : integer := 32);
    port(iD : in std_logic_vector(N-1 downto 0);
         iW : in std_logic;
         iClk : in std_logic;
         iRst : in std_logic;
         oD : out std_logic_vector(N-1 downto 0));
    end reg_N;

architecture structural of reg_N is
    component dffg is
    port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_D          : in std_logic;     -- Data value input
       o_Q          : out std_logic);   -- Data value output
    end component;
    
    component dffg2 is

    port(i_CLK        : in std_logic;     -- Clock input
       i_RST        : in std_logic;     -- Reset input
       i_WE         : in std_logic;     -- Write enable input
       i_D          : in std_logic;     -- Data value input
       o_Q          : out std_logic);   -- Data value output

    end component;

begin 
    N_bitReg: for i in 0 to 21 generate
        flipflop: dffg port map(
            i_CLK => iClk,
            i_RST => iRst,
            i_WE => iW,
            i_D => iD(i),
            o_Q => oD(i));
    end generate;
    flipFlop24: dffg2 port map(
            i_CLK => iClk,
            i_RST => iRst,
            i_WE => iW,
            i_D => iD(22),
            o_Q => oD(22));

    N_bitReg2: for i in 23 to N-1 generate
        flipflop: dffg port map(
            i_CLK => iClk,
            i_RST => iRst,
            i_WE => iW,
            i_D => iD(i),
            o_Q => oD(i));
    end generate;
end structural;
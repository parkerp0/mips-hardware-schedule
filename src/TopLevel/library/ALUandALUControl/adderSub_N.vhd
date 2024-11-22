-- N bit generic adder/subtractor with control

library IEEE;
use IEEE.std_logic_1164.all;

entity adderSub_N is
    generic(N : integer := 32);
    port(
        iA : in std_logic_vector(N-1 downto 0);
        iB : in std_logic_vector(N-1 downto 0);
        iSel : in std_logic;
        oC : out std_logic;
        oZ : out std_logic_vector(N-1 downto 0);
        oOvf : out std_logic);
end adderSub_N;

architecture structural of adderSub_N is
    component treeAdder_32 is
        generic(N : integer := 32);
        port(
        iA : in std_logic_vector(N-1 downto 0);
        iB : in std_logic_vector(N-1 downto 0);
        iC : in std_logic;
        oC : out std_logic;
        oZ : out std_logic_vector(N-1 downto 0);
        oOvf : out std_logic);
    end component;

    component mux2t1_N is
        generic(N : integer := 32);
        port(
        i_S          : in std_logic;
        i_D0         : in std_logic_vector(N-1 downto 0);
        i_D1         : in std_logic_vector(N-1 downto 0);
        o_O          : out std_logic_vector(N-1 downto 0));
    end component;

    signal invertPipe, muxPipe : std_logic_vector(N-1 downto 0);

begin


    invertPipe <= not iB;

    MUX1: mux2t1_N
    generic map(N => N)
    port map(
        i_S => iSel,
        i_D0 => iB,
        i_D1 => invertPipe,
        o_O => muxPipe);

    ADDER1: treeAdder_32
    generic map(N => N)
    port map(
        iA => iA,
        iB => muxPipe,
        iC => iSel,
        oC => oC,
        oZ => oZ,
        oOvf => oOvf);
end structural;
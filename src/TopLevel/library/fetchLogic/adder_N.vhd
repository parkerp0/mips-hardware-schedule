--n-bit generic adder
library IEEE;
use IEEE.std_logic_1164.all;

entity adder_N is
    generic(N :integer := 32);
    port(
        iA : in std_logic_vector(N-1 downto 0);
        iB : in std_logic_vector(N-1 downto 0);
        iC : in std_logic;
        oC : out std_logic;
        oZ : out std_logic_vector(N-1 downto 0);
        oOvf : out std_logic);
end adder_N;

architecture structural of adder_N is
    component adder1b is
        port(
        iA : in std_logic;
        iB : in std_logic;
        iC : in std_logic;
        oZ : out std_logic;
        oC : out std_logic);
    end component;
    signal carry : std_logic_vector(N downto 0);

begin
    carry(0) <= iC;
    N_bitadder: for i in 0 to N-1 generate
        G_bitadder: adder1b port map(
            iA => iA(i),
            iB => iB(i),
            iC => carry(i),
            oZ => oZ(i),
            oC => carry(i+1));
    end generate;

    oOvf <= carry(N) xor carry(N-1);
    oC <= carry(N);
end structural;
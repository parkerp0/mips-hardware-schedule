library IEEE;
use IEEE.std_logic_1164.all;

--AUTHOR PARKER PEDERSON
--kogge-stone design using radix 2, radix 4 probably better but anything will be faster than dmem acess anyway

--https://web.stanford.edu/class/archive/ee/ee371/ee371.1066/lectures/lect_04.2up.pdf
--main site for info on adder

--log_2(32) is 5 so this will require 5 layers + initial computation of Generate and Propogate

entity treeAdder_32 is
    generic(N : integer := 32); -- just to make compatibility
    port(--port match to previous adder DO NOT SET OTHER THAN 32 IT WILL NOT WORK
        iA : in std_logic_vector(N-1 downto 0);
        iB : in std_logic_vector(N-1 downto 0);
        iC : in std_logic;
        oC : out std_logic;
        oZ : out std_logic_vector(N-1 downto 0);
        oOvf : out std_logic);
end treeAdder_32;

architecture dataflow of treeAdder_32 is
    
    signal G0: std_logic_vector(N-1 downto 0);
    signal P0: std_logic_vector(N-1 downto 0);
    signal G1: std_logic_vector(N-1 downto 0);
    signal P1: std_logic_vector(N-1 downto 0);
    signal G2: std_logic_vector(N-1 downto 0);
    signal P2: std_logic_vector(N-1 downto 0);
    signal G3: std_logic_vector(N-1 downto 0);
    signal P3: std_logic_vector(N-1 downto 0);
    signal G4: std_logic_vector(N-1 downto 0);
    signal P4: std_logic_vector(N-1 downto 0);
    signal G5: std_logic_vector(N-1 downto 0);
    signal P5: std_logic_vector(N-1 downto 0);

    signal cOutTemp: std_logic;

    component firstLayer is
        port(
            iA: in std_logic;
            iB: in std_logic;
            oP: out std_logic;
            oG: out std_logic);
    end component;

    component GP_2 is
        port(
            iP0: in std_logic;
            iP1: in std_logic;
            iG0: in std_logic;
            iG1: in std_logic;
            oP: out std_logic;
            oG: out std_logic);
    end component;
    
    begin

    
    --layer 0, build P and G bits off of the inital inputs

    --pre process for Cin for P&G0 

    G0(0) <= (iA(0) and iC) or (iB(0) and iC) or (iA(0) and iB(0));
    P0(0) <= iA(0) xor iB(0);

    N_Layer0: for i in 1 to N-1 generate
        G_Layer0: firstLayer port map(
            iA => iA(i),
            iB => iB(i),
            oP => P0(i),
            oG => G0(i));
    end generate;

    --layer 1, start using GP 0 port is -1

    --steal G and P from layer 0

    G1(0) <= G0(0);
    P1(0) <= P0(0);

    N_Layer1: for i in 1 to N-1 generate
        G_Layer1: GP_2 port map(
            iP0 => P0(i-1),
            iP1 => P0(i),
            iG0 => G0(i-1),
            iG1 => G0(i),
            oP => P1(i),
            oG => G1(i));
    end generate;

    --layer 2, start using GP 0 port is -2

    --steal G and P from layer 1

    G2(1 downto 0) <= G1(1 downto 0);
    P2(1 downto 0) <= P1(1 downto 0);

    N_Layer2: for i in 2 to N-1 generate
        G_Layer2: GP_2 port map(
            iP0 => P1(i-2),
            iP1 => P1(i),
            iG0 => G1(i-2),
            iG1 => G1(i),
            oP => P2(i),
            oG => G2(i));
    end generate;

    --layer 3, start using GP 0 port is -4

    --steal G and P from layer 2

    G3(3 downto 0) <= G2(3 downto 0);
    P3(3 downto 0) <= P2(3 downto 0);

    N_Layer3: for i in 4 to N-1 generate
        G_Layer3: GP_2 port map(
            iP0 => P2(i-4),
            iP1 => P2(i),
            iG0 => G2(i-4),
            iG1 => G2(i),
            oP => P3(i),
            oG => G3(i));
    end generate;

    --layer 4, start using GP 0 port is -8

    --steal G and P from layer 3

    G4(7 downto 0) <= G3(7 downto 0);
    P4(7 downto 0) <= P3(7 downto 0);

    N_Layer4: for i in 8 to N-1 generate
        G_Layer4: GP_2 port map(
            iP0 => P3(i-8),
            iP1 => P3(i),
            iG0 => G3(i-8),
            iG1 => G3(i),
            oP => P4(i),
            oG => G4(i));
    end generate;

    --layer 5, start using GP 0 port is -16

    --steal G and P from layer 4

    G5(15 downto 0) <= G4(15 downto 0);
    P5(15 downto 0) <= P4(15 downto 0);

    N_Layer5: for i in 16 to N-1 generate
        G_Layer5: GP_2 port map(
            iP0 => P4(i-16),
            iP1 => P4(i),
            iG0 => G4(i-16),
            iG1 => G4(i),
            oP => P5(i),
            oG => G5(i));
    end generate;
    
    --sum layer

    --use initial propogates and final generates to build sum + output bits

    oZ(0) <= P0(0) xor iC;
    oZ(31 downto 1) <= P0(31 downto 1) xor G5(30 downto 0);
    oC <= G5(31);
    oOvf<= G5(31) xor G5(30); 


    end dataflow;
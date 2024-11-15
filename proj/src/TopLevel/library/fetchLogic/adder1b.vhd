--single bit adder with carry in a dataflow system 
--switch to structural if there are bug problems
library IEEE;
use IEEE.std_logic_1164.all;

entity adder1b is
    port(
        iA : in std_logic;
        iB : in std_logic;
        iC : in std_logic;
        oZ : out std_logic;
        oC : out std_logic);
end adder1b;

architecture dataflow of adder1b is
    signal mid : std_logic;
begin
    mid <= iA xor iB;
    oZ <= mid xor iC;
    oC <= (mid and iC) or (iA and iB);
end;
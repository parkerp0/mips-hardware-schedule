library IEEE;
use IEEE.std_logic_1164.all;

--AUTHOR PARKER PEDERSON

entity firstLayer is
    port(
        iA: in std_logic;
        iB: in std_logic;
        oP: out std_logic;
        oG: out std_logic);
end firstLayer;

architecture dataflow of firstLayer is
begin

oP <= iA xor iB;
oG <= iA and iB;

end dataflow ; -- dataflow
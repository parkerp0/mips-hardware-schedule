library IEEE;
use IEEE.std_logic_1164.all;

--AUTHOR PARKER PEDERSON

entity GP_2 is
    port(
        iP0: in std_logic;
        iP1: in std_logic;
        iG0: in std_logic;
        iG1: in std_logic;
        oP: out std_logic;
        oG: out std_logic);
end GP_2;

architecture dataflow of GP_2 is
begin

oP <= iP0 and iP1;
oG <= iG1 or (iP1 and iG0);
end dataflow ; -- dataflow
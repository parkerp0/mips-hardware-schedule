library IEEE;
use IEEE.std_logic_1164.all;

entity cHazard is
    port(
        i_ID_control: in std_logic;--if ID stage has a control signal in it
        i_EX_control: in std_logic;--if EX stage has control signal in it
        o_IF_stall: out std_logic;--route to and gate to stop updating PC
        o_IF_flush: out std_logic);--flush the IF registers if the current 
end cHazard;

architecture dataflow of cHazard is
begin

o_IF_stall <= i_ID_control or i_EX_control;
o_IF_flush <= i_ID_control or i_EX_control;


end dataflow;
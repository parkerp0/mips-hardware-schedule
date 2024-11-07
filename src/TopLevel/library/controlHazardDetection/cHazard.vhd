library IEEE;
use IEE.std_logic_1164.all;

entity cHazard is
    port(
        i_PC: in std_logic_vector(31 downto 0); --increamented PC
        i_finalTarget: in std_logic_vector(31 downto 0);--calculated target to go to the PC
        i_jump: in std_logic;--decoded jump signal from ID
        i_branch: in std_logic;--decoded branch signal from ID
        i_jr: in std_logic;--decoded jr signal from ID
        i_jal: in std_logic;--decoded JAL signal from ID
        o_bubble: out std_logic; --make a bubble in the pipeline
        o_Flush: out std_logic);--flush the pipeline
end cHazard;

architecture mixed of cHazard is

    begin

end mixed;
library IEEE;
use IEEE.std_logic_1164.all;

entity cHazard is
    port(
        i_PC: in std_logic_vector(31 downto 0); --increamented PC
        i_finalTarget: in std_logic_vector(31 downto 0);--calculated target to go to the PC
        i_jump: in std_logic;--decoded jump signal from ID
        i_branch: in std_logic;--decoded branch signal from ID
        i_jr: in std_logic;--decoded jr signal from ID
        i_jal: in std_logic;--decoded JAL signal from ID
        i_clk: in std_logic; --clock input for delay of signals

        o_IF_stall: out std_logic;--route to an and gate to stop updating PC

        --assume sync flushes for ease of use
        o_IF_flush: out std_logic;--+0 cycles from hazard
        o_ID_flush: out std_logic;--+1 cycle from hazard
        o_EX_flush: out std_logic;--+2 cycle from hazard
        o_MEM_flush: out std_logic);--+3 cycle from hazard
end cHazard;

architecture behavioral of cHazard is
--in current design all targets are resolved inside of EX stage
--if a control hazard is detected stop fetching until the correct wb is achieved

    signal startDelay: std_logic;
    --might be terrible idfk
    begin

    detect: process(i_jump,i_branch,i_jr,i_jal,startDelay)
    begin
        if((i_jump or i_branch or i_jr or i_jal) = '1') then
            startDelay <= '1';
        else if(startDelay = '1') then
            startDelay <= '1';
            else
            startDelay <= '0';
            end if;
        end if;
    end process;

    delay: process
    begin
        if(startDelay = '1') then
            o_IF_stall <= '1';
            o_IF_flush <= '1';
            wait until rising_edge(i_clk);
            o_IF_flush <= '0';
            o_IF_stall <= '0';
            o_ID_flush <= '1';
            wait until rising_edge(i_clk);
            o_ID_flush <= '0';
            o_EX_flush <= '1';
            wait until rising_edge(i_clk);
            o_EX_flush <= '0';
            o_MEM_flush <= '1';
            wait until rising_edge(i_clk);
            o_MEM_flush <= '0';
            startDelay <= '0';
        else
            o_IF_stall <= '0';
            o_IF_flush <= '0';
            o_ID_flush <= '0';
            o_EX_flush <= '0';
            o_MEM_flush <= '0';
        end if;
    end process;

end behavioral;
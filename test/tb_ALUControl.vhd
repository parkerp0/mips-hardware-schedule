library ieee;
use ieee.std_logic_1164.all;

entity tb_ALUControl is
end entity tb_ALUControl;

architecture testbench of tb_ALUControl is

    -- Component Declaration for the ALUControl
    component ALUControl is
        port(
            i_aluControl : in std_logic_vector(3 downto 0);  -- opcode
            i_function    : in std_logic_vector(5 downto 0);  -- function
            o_aluBus      : out std_logic_vector(3 downto 0)  -- ALU control signal
        );
    end component;

    -- Signals to connect to the ALUControl
    signal aluControl_signal : std_logic_vector(3 downto 0);
    signal function_signal   : std_logic_vector(5 downto 0);
    signal aluBus_signal     : std_logic_vector(3 downto 0);

begin

    -- Instantiate the ALUControl
    UUT: ALUControl
        port map(
            i_aluControl => aluControl_signal,
            i_function    => function_signal,
            o_aluBus      => aluBus_signal
        );

    -- Test process
    stimulus: process
    begin
        -- Test R-format instructions
        aluControl_signal <= "0000"; -- R-format opcode

        function_signal <= "100000";  -- add
        wait for 10 ns;
        assert (aluBus_signal = "0000") report "Failed: ADD" severity error;

        function_signal <= "100001";  -- addu
        wait for 10 ns;
        assert (aluBus_signal = "0001") report "Failed: ADDU" severity error;

        function_signal <= "100010";  -- sub
        wait for 10 ns;
        assert (aluBus_signal = "0010") report "Failed: SUB" severity error;

        function_signal <= "100011";  -- subu
        wait for 10 ns;
        assert (aluBus_signal = "0011") report "Failed: SUBU" severity error;

        function_signal <= "101010";  -- slt
        wait for 10 ns;
        assert (aluBus_signal = "0100") report "Failed: SLT" severity error;

        function_signal <= "100100";  -- and
        wait for 10 ns;
        assert (aluBus_signal = "0101") report "Failed: AND" severity error;

        function_signal <= "100101";  -- or
        wait for 10 ns;
        assert (aluBus_signal = "0110") report "Failed: OR" severity error;

        function_signal <= "100110";  -- xor
        wait for 10 ns;
        assert (aluBus_signal = "0111") report "Failed: XOR" severity error;

        function_signal <= "100111";  -- nor
        wait for 10 ns;
        assert (aluBus_signal = "1000") report "Failed: NOR" severity error;

        function_signal <= "000000";  -- sll
        wait for 10 ns;
        assert (aluBus_signal = "1001") report "Failed: SLL" severity error;

        function_signal <= "000010";  -- srl
        wait for 10 ns;
        assert (aluBus_signal = "1010") report "Failed: SRL" severity error;

        function_signal <= "000011";  -- sra
        wait for 10 ns;
        assert (aluBus_signal = "1011") report "Failed: SRA" severity error;

        -- Test I-format instructions
        aluControl_signal <= "1000";  -- addi
        function_signal <= (others => '0');  -- function code doesn't matter for addi
        wait for 10 ns;
        assert (aluBus_signal = "0000") report "Failed: ADDI" severity error;

        aluControl_signal <= "1001";  -- addiu
        wait for 10 ns;
        assert (aluBus_signal = "0001") report "Failed: ADDIU" severity error;

        aluControl_signal <= "1100";  -- andi
        function_signal <= (others => '0');  -- function code doesn't matter for andi
        wait for 10 ns;
        assert (aluBus_signal = "0101") report "Failed: ANDI" severity error;

        aluControl_signal <= "1101";  -- ori
        wait for 10 ns;
        assert (aluBus_signal = "0110") report "Failed: ORI" severity error;

        -- Test undefined cases
        aluControl_signal <= "1111";  -- undefined opcode
        function_signal <= (others => '0');  -- function code doesn't matter
        wait for 10 ns;
        assert (aluBus_signal = "1111") report "Failed: Undefined case" severity error;

        wait;  -- Wait indefinitely at the end
    end process stimulus;

end architecture testbench;


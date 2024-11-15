library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_ALU is
end entity tb_ALU;

architecture testbench of tb_ALU is

    -- Component Declaration for the ALU
    component ALU is
        port(
            i_A     : in std_logic_vector(31 downto 0);
            i_B     : in std_logic_vector(31 downto 0);
            i_shamt : in std_logic_vector(4 downto 0);
            i_S     : in std_logic_vector(3 downto 0);
            o_out   : out std_logic_vector(31 downto 0);
            o_Zero  : out std_logic;
            o_Carry : out std_logic
        );
    end component;

    -- Signals to connect to the ALU
    signal A      : std_logic_vector(31 downto 0);
    signal B      : std_logic_vector(31 downto 0);
    signal i_shamt : std_logic_vector(4 downto 0);
    signal S      : std_logic_vector(3 downto 0);
    signal o_out    : std_logic_vector(31 downto 0);
    signal Zero   : std_logic;
    signal Carry  : std_logic;

begin

    -- Instantiate the ALU
    UUT: ALU
        port map(
            i_A     => A,
            i_B     => B,
            i_shamt => i_shamt,
            i_S     => S,
            o_out   => o_out,
            o_Zero  => Zero,
            o_Carry => Carry
        );

    -- Test process
    stimulus: process
    begin
        i_shamt <= "00000"; --shift 0

        -- Test ADD
        A <= std_logic_vector(to_signed(10, 32));
        B <= std_logic_vector(to_signed(20, 32));
        S <= "0000"; -- add
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(30, 32))  ) --and Zero = '0' and Carry = '0'
        report "Failed: ADD" severity error;

        -- Test SUB
        A <= std_logic_vector(to_signed(30, 32));
        B <= std_logic_vector(to_signed(10, 32));
        S <= "0010"; -- sub
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(20, 32)) )--and Zero = '0' and Carry = '0'
        report "Failed: SUB" severity error;

        -- Test AND
        A <= std_logic_vector(to_signed(15, 32));
        B <= std_logic_vector(to_signed(5, 32));
        S <= "1001"; -- and
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(5, 32)) and Zero = '0' and Carry = '0')
        report "Failed: AND" severity error;

        -- Test OR
        A <= std_logic_vector(to_signed(5, 32));
        B <= std_logic_vector(to_signed(3, 32));
        S <= "1000"; -- or
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(7, 32)) and Zero = '0' and Carry = '0')
        report "Failed: OR" severity error;

        -- Test XOR
        A <= std_logic_vector(to_signed(6, 32));
        B <= std_logic_vector(to_signed(3, 32));
        S <= "1011"; -- xor
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(5, 32)) and Zero = '0' and Carry = '0')
        report "Failed: XOR" severity error;

        -- Test NOR
        A <= std_logic_vector(to_signed(5, 32));
        B <= std_logic_vector(to_signed(3, 32));
        S <= "1010"; -- nor
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(-8, 32)) and Zero = '0' and Carry = '0')
        report "Failed: NOR" severity error;

        -- Test SLL
        A <= std_logic_vector(to_signed(1, 32));
        B <= (others => '0'); -- Shift amount is given in `B`
        i_shamt <= "00001"; --shift 1
        --B(10 downto 6) <= "00001"; -- 1 shift left
        S <= "0101"; -- sll
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(2, 32)) and Zero = '0' and Carry = '0')
        report "Failed: SLL" severity error;

        -- Test SRL
        A <= std_logic_vector(to_signed(4, 32));
        B <= (others => '0'); -- Shift amount is given in `B`
        i_shamt <= "00001"; --shift 0
        --B(10 downto 6) <= "00001"; -- 1 shift right
        S <= "0111"; -- srl
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(2, 32)) and Zero = '0' and Carry = '0')
        report "Failed: SRL" severity error;

        -- Test SRA
        A <= std_logic_vector(to_signed(-4, 32)); -- -4 in signed
        B <= (others => '0'); -- Shift amount is given in `B`
        i_shamt <= "00001"; --shift 0
        --B(10 downto 6) <= "00001"; -- 1 shift right
        S <= "0110"; -- sra
        wait for 10 ns;
        assert (o_out = std_logic_vector(to_signed(-2, 32)) and Zero = '0' and Carry = '0')
        report "Failed: SRA" severity error;

        -- Test Undefined Operation
        A <= (others => '0');
        B <= (others => '0');
        S <= "1111"; -- undefined operation
        wait for 10 ns;
        assert (Zero = '1' and Carry = '0')
        report "Failed: Undefined operation" severity error;

        wait;  -- Wait indefinitely at the end
    end process stimulus;

end architecture testbench;


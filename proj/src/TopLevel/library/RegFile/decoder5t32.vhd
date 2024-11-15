-- non-generic 5 bit one hot decoder to arrive at 32 individual outputs
-- used mainly in regfile to determine which register is getting written to

library IEEE;
use IEEE.std_logic_1164.all;

entity decoder5t32 is
    port(
        iD : in std_logic_vector (4 downto 0); --use of vectors to allow for easy incrementing 
        iW : in std_logic; -- includes write enable while not strictly required b/c no write commands
        oD : out std_logic_vector (31 downto 0));
end decoder5t32;

architecture behavioral of decoder5t32 is
begin
dec: process(iW , iD) begin   
    if (iW = '0') then
        oD <= x"00000000";
    else
        case (iD) is
            when "00000" => oD <= x"00000001";
            when "00001" => oD <= x"00000002";
            when "00010" => oD <= x"00000004";
            when "00011" => oD <= x"00000008";
            when "00100" => oD <= x"00000010";
            when "00101" => oD <= x"00000020";
            when "00110" => oD <= x"00000040";
            when "00111" => oD <= x"00000080";
            when "01000" => oD <= x"00000100";
            when "01001" => oD <= x"00000200";
            when "01010" => oD <= x"00000400";
            when "01011" => oD <= x"00000800";
            when "01100" => oD <= x"00001000";
            when "01101" => oD <= x"00002000";
            when "01110" => oD <= x"00004000";
            when "01111" => oD <= x"00008000";
            when "10000" => oD <= x"00010000";
            when "10001" => oD <= x"00020000";
            when "10010" => oD <= x"00040000";
            when "10011" => oD <= x"00080000";
            when "10100" => oD <= x"00100000";
            when "10101" => oD <= x"00200000";
            when "10110" => oD <= x"00400000";
            when "10111" => oD <= x"00800000";
            when "11000" => oD <= x"01000000";
            when "11001" => oD <= x"02000000";
            when "11010" => oD <= x"04000000";
            when "11011" => oD <= x"08000000";
            when "11100" => oD <= x"10000000";
            when "11101" => oD <= x"20000000";
            when "11110" => oD <= x"40000000";
            when "11111" => oD <= x"80000000";
            when others => oD <= x"00000000";--needs to be here to catch inderminate cases
        end case;
    end if;
end process;

end behavioral;

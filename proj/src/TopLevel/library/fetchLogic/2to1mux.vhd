
library IEEE;
use IEEE.std_logic_1164.all;

entity mux2to1 is
port(
	isel : in std_logic;
	iD0  : in std_logic;
	iD1  : in std_logic;
	oD   : out std_logic);
end mux2to1;

architecture structural of mux2to1 is 
	signal sig_1 : std_logic;
begin 
	sig_1 <= (iD0 and (not isel)) or (iD1 and isel);
	oD <= sig_1;
end structural;



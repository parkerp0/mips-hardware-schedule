library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all; 

entity mux4t1 is
    generic(N : integer := 32); -- 
    port (i_S        : in std_logic_vector(1 downto 0);
       i_D0         : in std_logic_vector(N-1 downto 0); 
       i_D1         : in std_logic_vector(N-1 downto 0);
       i_D2         : in std_logic_vector(N-1 downto 0); 
       i_D3         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
end mux4t1;

architecture struct of mux4t1 is

    component mux2t1_N is
  generic(N : integer := 32); 
  port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(N-1 downto 0);
       i_D1         : in std_logic_vector(N-1 downto 0);
       o_O          : out std_logic_vector(N-1 downto 0));
       end component;

       signal s_D0 : std_logic_vector(N-1 downto 0);
       signal s_D1 : std_logic_vector(N-1 downto 0);
begin

    M1: mux2t1_N
     port MAP( i_S  =>i_s(0),
               i_D0 =>i_D0,
               i_D1 =>i_D1,
               o_O  =>s_D0);

    M2: mux2t1_N
     port MAP( i_S  =>i_s(0),
               i_D0 =>i_D2,
               i_D1 =>i_D3,
               o_O  =>s_D1);

    M3: mux2t1_N
     port MAP( i_S  =>i_s(1),
               i_D0 =>s_D0,
               i_D1 =>s_D1,
               o_O  =>o_O);
    end struct;
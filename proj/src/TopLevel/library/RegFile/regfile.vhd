-------------------------------------------------------------------------
-- Andres Lopez
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- regfile.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a MIPS register
-- file.
-- NOTES:
-- 
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity regfile is
  generic (N : integer := 32);
  port(i_CLK  : in std_logic;                        
       i_RST  : in std_logic;                         
       i_WE   : in std_logic;   
       i_1S, i_2S : in std_logic_vector(4 downto 0);                       
       i_S : in std_logic_vector(4 downto 0);
       i_D : in std_logic_vector(N-1 downto 0);
       o_1Out, o_2Out : out std_logic_vector(31 downto 0));
end regfile;

architecture mixed of regfile is

  component decoder5t32 is
    port(
        iD : in std_logic_vector (4 downto 0); --use of vectors to allow for easy incrementing 
        iW : in std_logic; -- includes write enable while not strictly required b/c no write commands
        oD : out std_logic_vector (31 downto 0));
  end component;

  component register_N
    port(i_CLK, i_RST, i_WE  : in std_logic;
		i_D  : in  std_logic_vector(N-1 downto 0);
		o_Q  : out std_logic_vector(N-1 downto 0));

  end component; 
  
  component mux32t1
    port(i_D0, i_D1, i_D2, i_D3, i_D4, i_D5, i_D6, i_D7, i_D8, i_D9, i_D10, i_D11, i_D12, i_D13, i_D14, i_D15,
         i_D16, i_D17, i_D18, i_D19, i_D20, i_D21, i_D22, i_D23, i_D24, i_D25, i_D26, i_D27, i_D28, i_D29, i_D30, i_D31 : in std_logic_vector(31 downto 0);
         i_S : in std_logic_vector(4 downto 0);
         o_O : out std_logic_vector(31 downto 0));
  end component;

  type reg_array is array(N-1 downto 0) of std_logic_vector(N-1 downto 0);
  signal reg_out : reg_array;
  signal dec_out : std_logic_vector(N-1 downto 0);

  
begin

  ---------------------------------------------------------------------------
  -- Level 0: Decode which register to write to and write data to registers.
  ---------------------------------------------------------------------------
   dec : decoder5t32 port MAP (iW  => i_WE,
			   iD   => i_S,
			   oD   => dec_out);

   REGS: for i in 1 to 31 generate
     regs : register_N port MAP (i_CLK  => i_CLK, 
			 	 i_RST  => i_RST, 
				 i_WE   => dec_out(i),
                      		 i_D    => i_D,
				 o_Q    => reg_out(i));
   end generate REGS;

   
    reg0 : register_N port MAP (i_CLK  => i_CLK,
			 	i_RST  => '1', 
				i_WE   => dec_out(0),
                      		i_D    => i_D,
				o_Q    => reg_out(0));
    
          
  --------------------------------------------------------------------------
  -- Level 1: Select the data from the multiplexers
  --------------------------------------------------------------------------
   mux1 : mux32t1 port MAP (i_D0  => reg_out(0),
                           i_D1  => reg_out(1),
                           i_D2  => reg_out(2),
                           i_D3  => reg_out(3),
                           i_D4  => reg_out(4),
                           i_D5  => reg_out(5),
                           i_D6  => reg_out(6),
                           i_D7  => reg_out(7),
                           i_D8  => reg_out(8),
                           i_D9  => reg_out(9),
                           i_D10  => reg_out(10),
                           i_D11  => reg_out(11),
                           i_D12  => reg_out(12),
                           i_D13  => reg_out(13),
                           i_D14  => reg_out(14),
                           i_D15  => reg_out(15),
                           i_D16  => reg_out(16),
                           i_D17  => reg_out(17),
                           i_D18  => reg_out(18),
                           i_D19  => reg_out(19),
                           i_D20  => reg_out(20),
                           i_D21  => reg_out(21),
                           i_D22  => reg_out(22),
                           i_D23  => reg_out(23),
                           i_D24  => reg_out(24),
                           i_D25  => reg_out(25),
                           i_D26  => reg_out(26),
                           i_D27  => reg_out(27),
                           i_D28  => reg_out(28),
                           i_D29  => reg_out(29),
                           i_D30  => reg_out(30),
                           i_D31  => reg_out(31),
                           i_S  => i_1S,
		           o_O    => o_1Out);

   mux2 : mux32t1 port MAP (i_D0  => reg_out(0),
                           i_D1  => reg_out(1),
                           i_D2  => reg_out(2),
                           i_D3  => reg_out(3),
                           i_D4  => reg_out(4),
                           i_D5  => reg_out(5),
                           i_D6  => reg_out(6),
                           i_D7  => reg_out(7),
                           i_D8  => reg_out(8),
                           i_D9  => reg_out(9),
                           i_D10  => reg_out(10),
                           i_D11  => reg_out(11),
                           i_D12  => reg_out(12),
                           i_D13  => reg_out(13),
                           i_D14  => reg_out(14),
                           i_D15  => reg_out(15),
                           i_D16  => reg_out(16),
                           i_D17  => reg_out(17),
                           i_D18  => reg_out(18),
                           i_D19  => reg_out(19),
                           i_D20  => reg_out(20),
                           i_D21  => reg_out(21),
                           i_D22  => reg_out(22),
                           i_D23  => reg_out(23),
                           i_D24  => reg_out(24),
                           i_D25  => reg_out(25),
                           i_D26  => reg_out(26),
                           i_D27  => reg_out(27),
                           i_D28  => reg_out(28),
                           i_D29  => reg_out(29),
                           i_D30  => reg_out(30),
                           i_D31  => reg_out(31),
                           i_S  => i_2S,
		           o_O    => o_2Out);
   
end mixed;
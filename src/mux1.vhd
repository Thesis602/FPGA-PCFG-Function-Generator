library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity mux1 is
    Port ( din0 : in  STD_LOGIC_VECTOR(7 downto 0);
           din1 : in  STD_LOGIC_VECTOR(7 downto 0);
           din2 : in  STD_LOGIC_VECTOR(7 downto 0);
           sel : in  STD_LOGIC_VECTOR(1 downto 0);
		   dout : out  STD_LOGIC_VECTOR(7 downto 0));
end mux1;

architecture Behavioral of mux1 is
begin
       dout <= din0 when sel = "00" else din1 when sel = "01" else din2 when sel = "10" else (others=>'0');
end Behavioral;
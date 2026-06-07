library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity mux0 is
    Port ( din0 : in  STD_LOGIC_VECTOR(7 downto 0);
           din1 : in  STD_LOGIC_VECTOR(7 downto 0);
           sel : in  STD_LOGIC;
           dout : out  STD_LOGIC_VECTOR(7 downto 0));
end mux0;

architecture Behavioral of mux0 is
begin
   dout <= din0 when sel = '0' else din1;
end Behavioral;
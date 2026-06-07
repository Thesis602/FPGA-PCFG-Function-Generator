library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity add_decoder is
    Port ( addr_in : in  STD_LOGIC_VECTOR (8 downto 0);
           cs : out STD_LOGIC_VECTOR(8 downto 0));
end add_decoder;

architecture Behavioral of add_decoder is
begin
    cs <= "000000001" when addr_in(8 downto 2) = "1010000" else --8254
          "000000010" when addr_in = "101110000" else --PC mode ram0
          "000000100" when addr_in = "101110001" else --PC mode ram1
          "000001000" when addr_in = "101110010" else --Transfer mode
          "000010000" when addr_in = "101100000" else --DA start
          "000100000" when addr_in = "101100001" else --DA stop
          "001000000" when addr_in = "101100010" else --AD mode
          "010000000" when addr_in = "110000000" else --DECIMATION
          "100000000" when addr_in = "100100000" else (others=>'0'); -- Software reset
end Behavioral;
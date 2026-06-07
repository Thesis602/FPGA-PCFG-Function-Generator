library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity lat1 is
    Port ( clk : in  STD_LOGIC;
	       din : in  STD_LOGIC_VECTOR(7 downto 0);
           en : in  STD_LOGIC;
		   dout : out  STD_LOGIC_VECTOR(7 downto 0)
		   );
end lat1;

architecture Behavioral of lat1 is
signal s_dout : std_logic_vector(7 downto 0) :=(others => '0');
begin
    process(clk)
    begin
	    if rising_edge(clk) then
			if en = '1' then
			    s_dout <= din;
			else
				s_dout <= s_dout;
			end if;
		end if;
	end process;
dout <= s_dout;
end Behavioral;

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity lat2 is
    Port ( 
	       clk : in std_logic;
		   en : in std_logic;
		   reset : in std_logic;
	       din : in std_logic_vector(7 downto 0);
		   dout : out std_logic_vector(7 downto 0)
		   );
end lat2;

architecture Behavioral of lat2 is

signal s_dout : std_logic_vector(7 downto 0) := (others=>'0');

begin
    process(clk)
	begin
	    if rising_edge(clk) then
		    if reset = '1' then
			    s_dout <= (others => '0');
			elsif en = '1' then
			    s_dout <= din;
		    else
			    s_dout <= s_dout;
			end if;
		end if;
	end process;
	
	dout <= s_dout;

end Behavioral;

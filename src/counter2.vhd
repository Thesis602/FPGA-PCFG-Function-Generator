library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity counter2 is
    Port ( clk : in  STD_LOGIC;
	       reset : in  STD_LOGIC;
           en : in  STD_LOGIC; 
           cnt : out  STD_LOGIC_VECTOR (1 downto 0));
end counter2;

architecture Behavioral of counter2 is

signal s_cnt : STD_LOGIC_VECTOR (1 downto 0) := "00";
signal s_tc : std_logic := '0';

begin
    process(clk)
    begin
        if rising_edge(clk) then
	        if reset = '1' then
		        s_cnt <= "00";
	        elsif en = '1' then
	        	if s_tc = '1' then
	        	    s_cnt <= "00";
	        	else
	        		s_cnt <= s_cnt + 1;
	        	end if;
	        else
	            s_cnt <= s_cnt;
            end if;		
        end if;
    end process;

    s_tc <= '1' when s_cnt = "11" else '0';
    cnt <= s_cnt;

end Behavioral;
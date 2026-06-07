library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity counter1 is
    Port (  clk : in  STD_LOGIC;
            en : in  STD_LOGIC;
	        reset : in  STD_LOGIC;
			comp : in std_logic_vector ( 10 downto 0);  
		    cnt : out  STD_LOGIC_VECTOR (10 downto 0));
end counter1;

architecture Behavioral of counter1 is
    signal s_cnt : STD_LOGIC_VECTOR (10 downto 0) := (others=>'0');
    signal s_tc : std_logic := '0';
begin

process(clk)
begin
if rising_edge(clk) then
			if reset = '1' then
		        s_cnt <= (others=>'0');
			elsif en = '1' then
				if s_tc = '1' then
				    s_cnt <= (others=>'0');
				else
				    s_cnt <= s_cnt + 1;
				end if;
			else
			   s_cnt <= s_cnt;
         end if;
end if;
end process;
		cnt <= s_cnt;
		s_tc <= '1' when (s_cnt >= comp - 1) or s_cnt = "11111111111" else '0';	
end Behavioral;
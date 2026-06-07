library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity lat0 is
    Port ( clk : in  STD_LOGIC;
	       cmd_in : in  STD_LOGIC;
           wen_in : in  STD_LOGIC;
           ren_in : in  STD_LOGIC;
           oeb_in : in  STD_LOGIC;
           addr_in : in  STD_LOGIC_VECTOR (8 downto 0);
           cmd_out : out  STD_LOGIC;
           wen_out : out  STD_LOGIC;
           ren_out : out  STD_LOGIC;
           oeb_out : out  STD_LOGIC;
           addr_out : out  STD_LOGIC_VECTOR (8 downto 0));
end lat0;

architecture Behavioral of lat0 is
begin
           process(clk)
			  begin
			    if rising_edge(clk) then
				 cmd_out <= cmd_in;
				 wen_out <= wen_in;
				 ren_out <= ren_in;
				 oeb_out <= oeb_in;
				 addr_out <= addr_in;
				 end if;
			  end process;
end Behavioral;

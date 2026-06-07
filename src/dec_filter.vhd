library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity dec_filter is
    Port ( 
	       clk : in std_logic;
		   en : in std_logic;
		   reset : in std_logic;
		   din : in std_logic_vector(7 downto 0);
		   dout : out std_logic_vector(7 downto 0));
end dec_filter;

architecture Behavioral of dec_filter is

--filter coefficients
constant coeff0 : std_logic_vector(9 downto 0) := "1111100110"; -- -26
constant coeff1 : std_logic_vector(9 downto 0) := "0001001110"; -- 78
constant coeff2 : std_logic_vector(9 downto 0) := "0000110110"; -- 54
constant coeff3 : std_logic_vector(9 downto 0) := "1111010111"; -- -41
constant coeff4 : std_logic_vector(9 downto 0) := "1110100011"; -- -93
constant coeff5 : std_logic_vector(9 downto 0) := "0000110010"; -- 50
constant coeff6 : std_logic_vector(9 downto 0) := "0101000001"; -- 321
constant coeff7 : std_logic_vector(9 downto 0) := "0111001101"; -- 461
constant coeff8 : std_logic_vector(9 downto 0) := "0101000001"; -- 321
constant coeff9 : std_logic_vector(9 downto 0) := "0000110010"; -- 50
constant coeff10 : std_logic_vector(9 downto 0) := "1110100011"; -- -93
constant coeff11 : std_logic_vector(9 downto 0) := "1111010111"; -- -41
constant coeff12 : std_logic_vector(9 downto 0) := "0000110110"; -- 54
constant coeff13 : std_logic_vector(9 downto 0) := "0001001110"; -- 78
constant coeff14 : std_logic_vector(9 downto 0) := "1111100110"; -- -26

--mult input
signal s_din0 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din1 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din2 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din3 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din4 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din5 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din6 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din7 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din8 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din9 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din10 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din11 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din12 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din13 : std_logic_vector(7 downto 0) := (others=>'0');
signal s_din14 : std_logic_vector(7 downto 0) := (others=>'0');

--mult output
signal s_dout0 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout1 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout2 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout3 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout4 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout5 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout6 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout7 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout8 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout9 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout10 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout11 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout12 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout13 : std_logic_vector(17 downto 0) := (others=>'0');
signal s_dout14 : std_logic_vector(17 downto 0) := (others=>'0');

--output addition step1
signal s_dout0_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout1_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout2_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout3_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout4_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout5_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout6_1 : std_logic_vector(18 downto 0) := (others=>'0');
signal s_dout7_1 : std_logic_vector(18 downto 0) := (others=>'0');

--output addition step2
signal s_dout0_2 : std_logic_vector(19 downto 0) := (others=>'0');
signal s_dout1_2 : std_logic_vector(19 downto 0) := (others=>'0');
signal s_dout2_2 : std_logic_vector(19 downto 0) := (others=>'0');
signal s_dout3_2 : std_logic_vector(19 downto 0) := (others=>'0');

--output addition step3
signal s_dout0_3 : std_logic_vector(20 downto 0) := (others=>'0');
signal s_dout1_3 : std_logic_vector(20 downto 0) := (others=>'0');

--filter output
signal s_dout : std_logic_vector(21 downto 0) := (others=>'0');

component multi is
    Port(  CLK : IN STD_LOGIC;
           A : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
           B : IN STD_LOGIC_VECTOR(9 DOWNTO 0);
           P : OUT STD_LOGIC_VECTOR(17 DOWNTO 0));
end component;

component lat1 is
    Port(  clk : in  STD_LOGIC;
	       din : in  STD_LOGIC_VECTOR(7 downto 0);
           en : in  STD_LOGIC;
		   dout : out  STD_LOGIC_VECTOR(7 downto 0));
end component;

component lat2 is
    Port(   clk : in std_logic;
		    en : in std_logic;
		    reset : in std_logic;
	        din : in std_logic_vector(7 downto 0);
		    dout : out std_logic_vector(7 downto 0));
end component;

begin
    mul0 : multi port map(
            CLK => clk,
            A => s_din0,
            B => coeff0,
            P => s_dout0);
    		
    mul1 : multi port map(
            CLK => clk,
            A => s_din1,
            B => coeff1,
            P => s_dout1);
    		
    mul2 : multi port map(
            CLK => clk,
            A => s_din2,
            B => coeff2,
            P => s_dout2);
    
    mul3 : multi port map(
            CLK => clk,
            A => s_din3,
            B => coeff3,
            P => s_dout3);
    		
    mul4 : multi port map(
            CLK => clk,
            A => s_din4,
            B => coeff4,
            P => s_dout4);
    
    mul5 : multi port map(
            CLK => clk,
            A => s_din5,
            B => coeff5,
            P => s_dout5);
    		
    mul6 : multi port map(
            CLK => clk,
            A => s_din6,
            B => coeff6,
            P => s_dout6);
    		
    mul7 : multi port map(
            CLK => clk,
            A => s_din7,
            B => coeff7,
            P => s_dout7);
    
    mul8 : multi port map(
            CLK => clk,
            A => s_din8,
            B => coeff8,
            P => s_dout8);
    		
    mul9 : multi port map(
            CLK => clk,
            A => s_din9,
            B => coeff9,
            P => s_dout9);
    		
    mul10 : multi port map(
            CLK => clk,
            A => s_din10,
            B => coeff10,
            P => s_dout10);
    		
    mul11 : multi port map(
            CLK => clk,
            A => s_din11,
            B => coeff11,
            P => s_dout11);
    		
    mul12 : multi port map(
            CLK => clk,
            A => s_din12,
            B => coeff12,
            P => s_dout12);
    
    mul13 : multi port map(
            CLK => clk,
            A => s_din13,
            B => coeff13,
            P => s_dout13);
    		
    mul14 : multi port map(
            CLK => clk,
            A => s_din14,
            B => coeff14,
            P => s_dout14);
	
	latch0 : lat2 port map(
	        clk => clk,
		    en => en,
		    reset => reset,
	        din => din,
		    dout => s_din0);
			
	latch1 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din0,
		    dout => s_din1);
			
	latch2 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din1,
		    dout => s_din2);
	
	latch3 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din2,
		    dout => s_din3);
	
	latch4 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din3,
		    dout => s_din4);
			
	latch5 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din4,
		    dout => s_din5);
			
	latch6 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din5,
		    dout => s_din6);
			
	latch7 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din6,
		    dout => s_din7);
	
	latch8 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din7,
		    dout => s_din8);
	
	latch9 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din8,
		    dout => s_din9);
			
	latch10 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din9,
		    dout => s_din10);
			
	latch11 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din10,
		    dout => s_din11);
			
	latch12 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din11,
		    dout => s_din12);
	
	latch13 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din12,
		    dout => s_din13);
	
	latch14 : lat1 port map(
	        clk => clk,
		    en => en,
	        din => s_din13,
		    dout => s_din14);
	
	--step1
	s_dout0_1 <= (s_dout0(17) & s_dout0) + (s_dout1(17) & s_dout1);
	s_dout1_1 <= (s_dout2(17) & s_dout2) + (s_dout3(17) & s_dout3);
	s_dout2_1 <= (s_dout4(17) & s_dout4) + (s_dout5(17) & s_dout5);
	s_dout3_1 <= (s_dout6(17) & s_dout6) + (s_dout7(17) & s_dout7);
	s_dout4_1 <= (s_dout8(17) & s_dout8) + (s_dout9(17) & s_dout9);
	s_dout5_1 <= (s_dout10(17) & s_dout10) + (s_dout11(17) & s_dout11);
	s_dout6_1 <= (s_dout12(17) & s_dout12) + (s_dout13(17) & s_dout13);
	s_dout7_1 <= (s_dout14(17) & s_dout14);
	
	--step2
	s_dout0_2 <= (s_dout0_1(18) & s_dout0_1) + (s_dout1_1(18) & s_dout1_1);
	s_dout1_2 <= (s_dout2_1(18) & s_dout2_1) + (s_dout3_1(18) & s_dout3_1);
	s_dout2_2 <= (s_dout4_1(18) & s_dout4_1) + (s_dout5_1(18) & s_dout5_1);
	s_dout3_2 <= (s_dout6_1(18) & s_dout6_1) + (s_dout7_1(18) & s_dout7_1);
	
	--step3
	s_dout0_3 <= (s_dout0_2(19) & s_dout0_2) + (s_dout1_2(19) & s_dout1_2);
	s_dout1_3 <= (s_dout2_2(19) & s_dout2_2) + (s_dout3_2(19) & s_dout3_2);
	
	--output
	s_dout <= (s_dout0_3(20) & s_dout0_3) + (s_dout1_3(20) & s_dout1_3);
	
	dout <= s_dout(17 downto 10);
end Behavioral;

--------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 2019/05/29 20:58:44
-- Design Name: 
-- Module Name: PCFG_top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
--
-- Notes: 
-- This testbench has been automatically generated using types std_logic and
-- std_logic_vector for the ports of the unit under test.  Xilinx recommends
-- that these types always be used for the top-level I/O of a design in order
-- to guarantee that the testbench will bind correctly to the post-implementation 
-- simulation model.
--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--USE ieee.numeric_std.ALL;
 
ENTITY tb_pcfg IS
END tb_pcfg;
 
ARCHITECTURE behavior OF tb_pcfg IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT PCFG_TOP
    PORT(
         m_fpga_clk                  : in std_logic;
         m_fpga_reset                : in std_logic;                -- active low
         m_adc_d                     : in std_logic_vector (7 downto 0);
         m_address                   : IN std_logic_vector(8 downto 0);	
         m_cmd_data                  : IN std_logic;
         m_oe_b                      : IN std_logic;
         m_wen                       : IN std_logic;
         m_ren                       : IN std_logic;
         
         ---------------------------------------------OUTPUT	
         m_dac_d                     : out std_logic_vector (7 downto 0);
         m_dac_gain_d                : out std_logic_vector (7 downto 0);
         m_adc_clk                   : out std_logic;
         m_dac_clk                   : out std_logic;
         m_dac_gain_clk              : out std_logic;
         
         -------------------------------------------------INOUT
         m_data                      : INOUT std_logic_vector(7 downto 0);
         
         -------------------------------------------------debugging
         m_debug_header              : out std_logic_vector (15 downto 0);
         m_debug_sw                  : in std_logic_vector (7 downto 0);
         m_debug_led                 : out std_logic_vector (7 downto 0)
         
        );
    END COMPONENT;
    

   --Inputs
   signal m_reset_b : std_logic := '0';
   signal m_clk : std_logic := '0';
   signal m_address : std_logic_vector(8 downto 0) := (others => '0');
   signal m_cmd_data : std_logic := '0';
   signal m_OE_b : std_logic := '1';
   signal m_wen : std_logic := '0';
   signal m_ren : std_logic := '0';
   signal m_ADC_data : std_logic_vector(7 downto 0) := (others => '0');

	--BiDirs
   signal m_data : std_logic_vector(7 downto 0);

 	--Outputs
   signal m_dac_gain_d : std_logic_vector(7 downto 0);
   signal m_DAC_data : std_logic_vector(7 downto 0);
   signal m_DAC_clk : std_logic;
   signal m_dac_gain_clk : std_logic;
   signal m_AD9283_clk : std_logic;
   signal m_led : std_logic_vector(7 downto 0);
   signal m_header : std_logic_vector(15 downto 0);
   signal m_switch : std_logic_vector(7 downto 0);
   
   -- Clock period definitions
   constant m_clk_period : time := 25 ns;
 
   
   procedure CMD_WR(
				Addr 						: in 	std_logic_vector(8 downto 0);
				Data_in	 					: in	std_logic_vector(7 downto 0);
				signal 		Address_tmp		: out	std_logic_vector(8 downto 0);
				signal		Data_tmp		: out	std_logic_vector(7 downto 0);
				signal		CMD_DATA_tmp	: out	std_logic;
				signal		WEN_tmp			: out	std_logic;
				signal		REN_tmp			: out	std_logic;
				signal 		n_OE			: out   std_logic) is
	begin
	 
		Address_tmp				<= Addr; 
		Data_tmp   				<= Data_in;
		CMD_DATA_tmp 			<= '1';
		WEN_tmp 				<= '0';
		REN_tmp 				<= '0';
		n_OE					<= '1';
		wait for m_clk_period*5;
	
		WEN_tmp 				<= '1';
		wait for m_clk_period*5;
		
		Address_tmp				<= (others=>'Z'); 
		Data_tmp   				<= (others=>'Z');
		CMD_DATA_tmp			<= '0';
		WEN_tmp 				<= '0';
		wait for 10 ns;
	end CMD_WR; 
	
	----CMD_RD------------------------------------------------------------------
	procedure CMD_RD(
				Addr						: in	std_logic_vector(8 downto 0);
				signal 		Address_tmp		: out	std_logic_vector(8 downto 0);
				signal 		Data_tmp		: inout	std_logic_vector(7 downto 0);
				signal		CMD_DATA_tmp	: out	std_logic;
				signal		WEN_tmp			: out	std_logic;
				signal		REN_tmp			: out	std_logic;
				signal		n_OE			: out	std_logic
				) is
	begin
		Address_tmp				<= Addr; 
		CMD_DATA_tmp 			<= '1';
		WEN_tmp 				<= '0';
		REN_tmp 				<= '0';
		n_OE					<= '0';
		Data_tmp				<= "ZZZZZZZZ";
		wait for m_clk_period*5;
		REN_tmp 				<= '1';
		wait for m_clk_period*5;
		Address_tmp				<= (others=>'Z'); 
		CMD_DATA_tmp			<= '0';
		REN_tmp 				<= '0';
		n_OE					<= '1';
		wait for 10 ns;
	end CMD_RD;

   
BEGIN
 
	-- Instantiate the Unit Under Test (UUT)
   uut: PCFG_TOP PORT MAP (
         m_fpga_clk          =>    m_clk,         
         m_fpga_reset        =>    m_reset_b,     
         m_adc_d             =>    m_ADC_data,    
         m_address           =>    m_address,     
         m_cmd_data          =>    m_cmd_data,    
         m_oe_b              =>    m_OE_b,        
         m_wen               =>    m_wen,         
         m_ren               =>    m_ren,        
         m_dac_d             =>    m_DAC_data,    
         m_dac_gain_d        =>    m_dac_gain_d,  
         m_adc_clk           =>    m_AD9283_clk,  
         m_dac_clk           =>    m_DAC_clk,     
         m_dac_gain_clk      =>    m_dac_gain_clk,
         m_data              =>    m_data,
         m_debug_header      =>    m_header,                      
         m_debug_sw          =>    m_switch,                          
         m_debug_led         =>    m_led                         
         );
		 
		 ----------------------------
                               
	     
         ----------------------------
   -- Clock process definitions
   m_clk_process : process
   begin 
		m_clk <= '0';
		wait for m_clk_period/2;
		m_clk <= '1';
		wait for m_clk_period/2;
   end process;
 
 
--    Stimulus process
   stim_proc: process
   begin		
      -- hold reset state for 100 ns.
		wait for 100 ns;	
		m_reset_b  <= '1';
		wait for 5 us;
		
		 -- 8254 setting (m_clk를 4분주해서 div_clk을 만들기 위한 과정)
	    CMD_WR("101000011","00110110",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 5 us;
	    CMD_WR("101000000","00000100",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);	-- LSB 04
		wait for 5 us;
	    CMD_WR("101000000","00000000",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);  -- MSB 00
		wait for 5 us;

				
		for i in 0 to 99 loop			
		    CMD_WR('1' & x"70",conv_std_logic_vector(i,8),m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);	-- RAM0에 100개 쓰기
		    wait for 3 us;
		end loop;
		
		for i in 0 to 99 loop
		    CMD_RD('1' & x"70",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);  -- RAM0에 100개 읽기
			wait for 3 us;
		end loop;
		
		for i in 0 to 99 loop			
		    CMD_WR('1' & x"70",conv_std_logic_vector(i,8),m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);	-- RAM0에 100개 쓰기
		    wait for 3 us;
		end loop;
		
		
		CMD_WR('1' & x"80",x"0A",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 100 us;
		for i in 0 to 99 loop
		    CMD_RD('1' & x"71",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);  -- RAM0에 100개 읽기
			wait for 3 us;
		end loop;
		
		CMD_RD('1' & x"60",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 100 us;
		CMD_WR('1' & x"61",x"0A",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 3 us;
		CMD_WR('1' & x"72",x"0A",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 100 us;
		CMD_WR('1' & x"62",x"0A",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 100 us;
		CMD_WR('1' & x"20",x"0A",m_address,m_data,m_cmd_data,m_wen,m_ren,m_OE_b);
		wait for 3 us;
      wait;
   end process;

END;
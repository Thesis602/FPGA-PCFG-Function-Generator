library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
Library UNISIM;
use UNISIM.vcomponents.all;

entity PCFG_TOP is
PORT( ---------------------------------------------INPUT
        m_fpga_clk                  : in std_logic;
        m_fpga_reset                : in std_logic;        -- active low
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
end PCFG_TOP;

architecture Behavioral of PCFG_TOP is


---=========== COMPONENT ===================

component TOP_8254 is
    Port ( m_clk0    : in  STD_LOGIC;
           m_clk1    : in  STD_LOGIC;
           m_clk2    : in  STD_LOGIC;
           m_clk_ctr : in  STD_LOGIC;
           m_reset   : in STD_LOGIC;
           m_data    : in  STD_LOGIC_VECTOR (7 downto 0);
           m_gate0   : in  STD_LOGIC;
           m_gate1   : in  STD_LOGIC;
           m_gate2   : in  STD_LOGIC;
           m_addr    : in  STD_LOGIC_VECTOR (1 downto 0);
           m_cs_b    : in  STD_LOGIC;
           m_wr_b    : in  STD_LOGIC;
          
           m_out0    : out  STD_LOGIC;
           m_out1    : out  STD_LOGIC;
           m_out2    : out  STD_LOGIC);
end component;

component lat0 is
    Port(  clk : in  STD_LOGIC;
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
end component;

component lat1 is
    Port(  clk : in  STD_LOGIC;
           din : in  STD_LOGIC_VECTOR(7 downto 0);
           en : in  STD_LOGIC;
          dout : out  STD_LOGIC_VECTOR(7 downto 0));
end component;

component mux0 is
    Port(  din0 : in  STD_LOGIC_VECTOR(7 downto 0);
           din1 : in  STD_LOGIC_VECTOR(7 downto 0);
           sel : in  STD_LOGIC;
           dout : out  STD_LOGIC_VECTOR(7 downto 0));
end component;

component mux1 is
    Port(  din0 : in  STD_LOGIC_VECTOR(7 downto 0);
           din1 : in  STD_LOGIC_VECTOR(7 downto 0);
           din2 : in  STD_LOGIC_VECTOR(7 downto 0);
           sel : in  STD_LOGIC_VECTOR(1 downto 0);
           dout : out  STD_LOGIC_VECTOR(7 downto 0));
end component;

component add_decoder is
    Port(  addr_in : in  STD_LOGIC_VECTOR (8 downto 0);
           cs : out STD_LOGIC_VECTOR(8 downto 0));
end component;

component controller is
    Port(   s_clk: in STD_LOGIC;  --m_clk
			sys_reset : in  STD_LOGIC;  --system reset
			cs : in STD_LOGIC_VECTOR(8 downto 0);
		    --0:140H~143H 8254 setting, 1:170H RAM0 2:171H RAM1 3:172H Data transfer
		    --4:160H DA start 5:161H DA stop 6: 162H AD 7:180H Decimation
		    --8:120H software reset
            cmd: in std_logic; -- latch s_cmd
		    wen : in  STD_LOGIC; --latch s_wen
            ren : in  STD_LOGIC; --latch s_ren
           
			ram0_cnt_in : in  STD_LOGIC_VECTOR (10 downto 0); --RAM0 Port A addr cnt
            ram1_cnt_in : in  STD_LOGIC_VECTOR (10 downto 0); --RAM1 Port A addr cnt
            adram_cnt_in : in  STD_LOGIC_VECTOR (10 downto 0); -- AD RAM Port A addr cnt
            ram0_cnt_out : in  STD_LOGIC_VECTOR (10 downto 0); --RAM0 Port B addr cnt
            ram1_cnt_out : in  STD_LOGIC_VECTOR (10 downto 0); --RAM1 Port B addr cnt
            adram_cnt_out : in  STD_LOGIC_VECTOR (10 downto 0); -- AD RAM Port B addr cnt
           
		    dec_out_cnt : in std_logic_vector(10 downto 0); --dec state cnt count signal
			
			adlen : in  STD_LOGIC_VECTOR (7 downto 0); -- AD RAM end cnt
			  ----------------------------------in----------------------------------
			  ----------------------------------out---------------------------------
			  
            ram0_mux_s0 : out STD_LOGIC; --RAM0 din select
			ram0_cnt_en_in : out STD_LOGIC;  --RAM0 Port A addr counter enable
			ram0_cnt_reset_in : out STD_LOGIC; --RAM0 Port A addr counter reset
			ram0_wen : out STD_LOGIC; --RAM0 write enable
            ram0_cnt_en_out : out STD_LOGIC;  --RAM0 Port B addr counter enable
            ram0_cnt_reset_out : out STD_LOGIC; --RAM0 Port B addr counter reset
            ram0_ren : out STD_LOGIC; --RAM0 read enable
			
            ram1_mux_sel : out STD_LOGIC_VECTOR(1 downto 0);  --RAM1 din select
			ram1_cnt_en_in : out  STD_LOGIC; --RAM1 Port A addr counter enable
            ram1_wen : out  STD_LOGIC; --RAM1 write enable
			ram1_cnt_reset_in : out STD_LOGIC; --RAM1 Port A addr counter reset
            ram1_cnt_en_out : out  STD_LOGIC; --RAM1 Port B addr counter enable
            ram1_cnt_reset_out : out STD_LOGIC; --RAM1 Port B addr counter reset
            ram1_ren : out  STD_LOGIC; --RAM1 read enable
			
			da_latch_en : out  STD_LOGIC; --da_latch enable
			daram_cnt_en_in : out  STD_LOGIC; --DA RAM Port A addr counter enable
			daram_cnt_reset_in : out STD_LOGIC; --DA RAM Port A addr counter reset
			daram_wen : out  STD_LOGIC; --DA RAM write enable
            daram_cnt_en_out : out  STD_LOGIC; --DA RAM Port B addr counter enable
            daram_cnt_reset_out : out STD_LOGIC; --DA RAM Port B addr counter reset
            daram_ren : out  STD_LOGIC; --DA RAM read enable
            
			ad_latch_en : out  STD_LOGIC; --ad_latch enable
			adram_cnt_en_in : out  STD_LOGIC; --AD RAM Port A addr counter enable
			adram_cnt_reset_in : out STD_LOGIC; --AD RAM Port A addr counter reset
			adram_wen : out  STD_LOGIC; -- AD RAM write enable
			adram_cnt_en_out : out  STD_LOGIC; -- AD RAM Port B addr counter enable
            adram_cnt_reset_out : out STD_LOGIC; --AD RAM Port B addr counter reset
            adram_ren : out  STD_LOGIC; -- AD RAM read enable
			
			in_latch_en : out STD_LOGIC; --in_latch enable
            out_latch_en : out STD_LOGIC;  --out_latch enable
			tri_buffer_en : out STD_LOGIC; -- tri-state buffer enable
			out_mux_s0 : out STD_LOGIC;  --out_mux select
           
            reset_filter : out  STD_LOGIC; --filter reset
            en_filter : out  STD_LOGIC; --filter latch enable
			  
			s_adlen_latch_en : out std_logic; -- adlen_latch enable
			
			dec_reset : out std_logic;
			dec_en : out std_logic
         );
end component;

component counter0 is
    Port(  reset : in  STD_LOGIC;
           en : in  STD_LOGIC;
           clk : in  STD_LOGIC;     
         cnt : out  STD_LOGIC_VECTOR (10 downto 0));
end component;

component counter1 is
    Port(   reset : in  STD_LOGIC;
            en : in  STD_LOGIC;
         comp : in std_logic_vector ( 10 downto 0);  
            clk : in  STD_LOGIC;
          cnt : out  STD_LOGIC_VECTOR (10 downto 0));
end component;

component RAM_s is
    Port(  clka : IN STD_LOGIC;
           ena : IN STD_LOGIC;
           wea : IN STD_LOGIC_VECTOR(0 DOWNTO 0);
           addra : IN STD_LOGIC_VECTOR(10 DOWNTO 0);
           dina : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
           clkb : IN STD_LOGIC;
           enb : IN STD_LOGIC;
           addrb : IN STD_LOGIC_VECTOR(10 DOWNTO 0);
           doutb : OUT STD_LOGIC_VECTOR(7 DOWNTO 0));
end component;

component dec_filter is
    Port(  clk : in std_logic;
         en : in std_logic;
         reset : in std_logic;
         din : in std_logic_vector(7 downto 0);
         dout : out std_logic_vector(7 downto 0));
end component;
--==============================================================================================================
--==============================================================================================================

signal s_clk : std_logic;
--=== signals

---8254
signal s_m_8254_gate0            : std_logic; 
signal s_m_8254_gate1            : std_logic; 
signal s_m_8254_gate2            : std_logic; 

signal sys_clk : std_logic;
signal s_reset_b : std_logic;

signal s_debug_led : std_logic_vector(6 downto 0);
signal s_debug_sw     : std_logic_vector (7 downto 0);
signal s_debug_header : std_logic_vector (15 downto 2);

---latch
signal s_cmd : std_logic;
signal s_wen : std_logic;
signal s_ren : std_logic;
signal s_oeb : std_logic;
signal s_addr : std_logic_vector(8 downto 0);

--signal ram wea
signal ram_wea : std_logic_vector(0 downto 0) := "1";

--address decoder
signal s_cs : std_logic_vector(8 downto 0);

--controller in signal
signal s_ram0_cnt_in : STD_LOGIC_VECTOR(10 downto 0);
signal s_ram0_cnt_out : STD_LOGIC_VECTOR (10 downto 0);
signal s_ram1_cnt_in : STD_LOGIC_VECTOR (10 downto 0);
signal s_ram1_cnt_out : STD_LOGIC_VECTOR (10 downto 0);
signal s_adram_cnt_in : STD_LOGIC_VECTOR (10 downto 0);
signal s_adram_cnt_out : STD_LOGIC_VECTOR (10 downto 0);

signal s_dec_out_cnt : std_logic_vector(10 downto 0); --dec state clk count signal

signal s_adlen : STD_LOGIC_VECTOR (7 downto 0);

--controller out signal
signal s_ram0_mux_s0 : STD_LOGIC; --RAM0 din select
signal s_ram0_cnt_reset_in : STD_LOGIC; --RAM0 Port A addr counter reset
signal s_ram0_cnt_reset_out : STD_LOGIC; --RAM0 Port B addr counter reset
signal s_ram0_wen : STD_LOGIC; --RAM0 write enable
signal s_ram0_ren : STD_LOGIC; --RAM0 read enable
signal s_ram0_cnt_en_in : STD_LOGIC;  --RAM0 Port A addr counter enable
signal s_ram0_cnt_en_out : STD_LOGIC;  --RAM0 Port B addr counter enable

signal s_ram1_mux_sel : STD_LOGIC_VECTOR(1 downto 0);  --RAM1 din select
signal s_ram1_cnt_reset_in : STD_LOGIC; --RAM1 Port A addr counter reset
signal s_ram1_cnt_reset_out : STD_LOGIC; --RAM1 Port B addr counter reset
signal s_ram1_wen : STD_LOGIC; --RAM1 write enable
signal s_ram1_ren : STD_LOGIC; --RAM1 read enable
signal s_ram1_cnt_en_in : STD_LOGIC; --RAM1 Port A addr counter enable
signal s_ram1_cnt_en_out : STD_LOGIC; --RAM1 Port B addr counter enable

signal s_da_latch_en : STD_LOGIC; --da_latch enable
signal s_daram_cnt_reset_in : STD_LOGIC; --DA RAM Port A addr counter reset
signal s_daram_cnt_reset_out : STD_LOGIC; --DA RAM Port B addr counter reset
signal s_daram_wen : STD_LOGIC; --DA RAM write enable
signal s_daram_ren : STD_LOGIC; --DA RAM read enable
signal s_daram_cnt_en_in : STD_LOGIC; --DA RAM Port A addr counter enable
signal s_daram_cnt_en_out : STD_LOGIC; --DA RAM Port B addr counter enable
         
signal s_ad_latch_en : STD_LOGIC; --ad_latch enable
signal s_adram_cnt_reset_in : STD_LOGIC; --AD RAM Port A addr counter reset
signal s_adram_cnt_reset_out : STD_LOGIC; --AD RAM Port B addr counter reset
signal s_adram_wen : STD_LOGIC; -- AD RAM write enable
signal s_adram_ren : STD_LOGIC; -- AD RAM read enable
signal s_adram_cnt_en_in : STD_LOGIC; --AD RAM Port A addr counter enable
signal s_adram_cnt_en_out : STD_LOGIC; -- AD RAM Port B addr counter enable

signal s_in_latch_en : STD_LOGIC; --in_latch enable
signal s_out_latch_en : STD_LOGIC;  --out_latch enable
signal s_tri_buffer_en : STD_LOGIC; -- tri-state buffer enable
signal s_out_mux_s0 : STD_LOGIC;  --out_mux select

signal s_reset_filter : STD_LOGIC; --filter reset
signal s_en_filter : STD_LOGIC; --filter latch enable

signal s_adlen_latch_en : std_logic; -- adlen_latch enable

signal s_dec_reset : std_logic;
signal s_dec_en : std_logic;

--daram address counter
signal s_daram_cnt_in : std_logic_vector(10 downto 0);
signal s_daram_cnt_out : std_logic_vector(10 downto 0);

--data bus
signal s_din :std_logic_vector(7 downto 0); --pc to in_latch and adlen_latch and 8254
signal s_dout_inlat : std_logic_vector(7 downto 0); --in_latch to ram0_mux din0/ram1_mux din2
signal s_dout_outlat : std_logic_vector(7 downto 0); --out_latch to tri-state buffer
signal s_dout_outmux : std_logic_vector(7 downto 0); --out_mux to out_latch
signal s_dout_ram0mux : std_logic_vector(7 downto 0); --ram0_mux to ram0 din
signal s_dout_ram0 : std_logic_vector(7 downto 0); --ram0 to out_mux din0/ram1_mux din1/filter din
signal s_dout_ram1mux : std_logic_vector(7 downto 0); --ram1_mux to ram1
signal s_dout_ram1 : std_logic_vector(7 downto 0); --ram1 to out_mux din1/damux
signal s_dout_filter : std_logic_vector(7 downto 0); --filter to ram1_mux_din0
signal s_dout_da : std_logic_vector(7 downto 0); --da_ram to da_latch
signal s_dout_dalat : std_logic_vector(7 downto 0); --da_latch to DAC
signal s_dout_ad : std_logic_vector(7 downto 0); --ad_ram to ram0_mux din1
signal s_din_adlat : std_logic_vector(7 downto 0); --ADC to ad_latch
signal s_dout_adlat : std_logic_vector(7 downto 0); --ad_latch to ad_ram
--==============================================================================================================



                                                -- Code Input --


--==============================================================================================================


begin

s_reset_b <= m_fpga_reset;

--global iobuf
s_clk_g : IBUFG generic map (IOSTANDARD => "LVCMOS_33")
port map(I=>m_fpga_clk, O=>s_clk);

m_dac_clk   <= sys_clk;    -- dac clk
m_adc_clk   <= sys_clk;    -- adc clk

--tri-state buffer
s_din <= m_data;
m_data <= s_dout_outlat when s_tri_buffer_en = '1' else (others => 'Z');

--signal
s_din_adlat <= m_adc_d;
m_dac_d <= s_dout_dalat;

clk_gen : TOP_8254 port map( 
           m_clk0    => s_clk,
           m_clk1    => s_clk,
           m_clk2    => s_clk,
           m_clk_ctr => s_clk,
           m_reset   => not s_reset_b,
           m_data    => m_data,                  
           m_gate0   => s_m_8254_gate0,
           m_gate1   => s_m_8254_gate1,
           m_gate2   => s_m_8254_gate2,
           m_addr    => s_addr(1 downto 0),
           m_cs_b    => not s_cs(0),                      -- chip select signal
           m_wr_b    => not m_wen,
         m_out0    => sys_clk,
           m_out1    => open,
           m_out2    => open
         );
         
s_m_8254_gate0   <= '1';
s_m_8254_gate1   <= '1';
s_m_8254_gate2   <= '1';

address_decoder : add_decoder port map(
           addr_in => s_addr,
         cs => s_cs);

signal_controller : controller port map(
           s_clk => s_clk,
		   sys_reset => m_fpga_reset,
		   cs => s_cs,
		   cmd => s_cmd,
           wen => s_wen,
           ren  => s_ren,
           
           ram0_cnt_in => s_ram0_cnt_in,
           ram1_cnt_in => s_ram1_cnt_in,
           adram_cnt_in => s_adram_cnt_in,
           ram0_cnt_out => s_ram0_cnt_out,
           ram1_cnt_out => s_ram1_cnt_out,
           adram_cnt_out => s_adram_cnt_out,
              
           dec_out_cnt => s_dec_out_cnt,
              
           adlen => s_adlen,
           ----------------------------------in----------------------------------
           ----------------------------------out---------------------------------
           ram0_mux_s0 => s_ram0_mux_s0,
           ram0_cnt_en_in => s_ram0_cnt_en_in,
           ram0_cnt_reset_in => s_ram0_cnt_reset_in,
           ram0_wen => s_ram0_wen,
           ram0_cnt_en_out => s_ram0_cnt_en_out,
           ram0_cnt_reset_out => s_ram0_cnt_reset_out,
           ram0_ren => s_ram0_ren,
         
           ram1_mux_sel => s_ram1_mux_sel,
           ram1_cnt_en_in => s_ram1_cnt_en_in,
           ram1_cnt_reset_in => s_ram1_cnt_reset_in,
           ram1_wen => s_ram1_wen,
           ram1_cnt_en_out => s_ram1_cnt_en_out,
           ram1_cnt_reset_out => s_ram1_cnt_reset_out,
           ram1_ren => s_ram1_ren,
         
           da_latch_en => s_da_latch_en,
           daram_cnt_en_in => s_daram_cnt_en_in,
           daram_cnt_reset_in => s_daram_cnt_reset_in,
           daram_wen => s_daram_wen,
           daram_cnt_en_out => s_daram_cnt_en_out,
           daram_cnt_reset_out => s_daram_cnt_reset_out,
           daram_ren => s_daram_ren,
              
           ad_latch_en => s_ad_latch_en,
           adram_cnt_en_in => s_adram_cnt_en_in,
           adram_cnt_reset_in => s_adram_cnt_reset_in,
           adram_wen => s_adram_wen,
           adram_cnt_en_out => s_adram_cnt_en_out,
           adram_cnt_reset_out => s_adram_cnt_reset_out,
           adram_ren => s_adram_ren,
         
           in_latch_en => s_in_latch_en,
           out_latch_en => s_out_latch_en,
           tri_buffer_en => s_tri_buffer_en,
           out_mux_s0 => s_out_mux_s0,
              
           reset_filter => s_reset_filter,
           en_filter => s_en_filter,
           
           s_adlen_latch_en => s_adlen_latch_en,
         
           dec_reset => s_dec_reset,
           dec_en => s_dec_en);

latch : lat0 port map(
           clk => s_clk,
           cmd_in => m_cmd_data,
           wen_in => m_wen,
           ren_in => m_ren,
           oeb_in => m_oe_b,
           addr_in => m_address,
           cmd_out => s_cmd,
           wen_out => s_wen,
           ren_out => s_ren,
           oeb_out => s_oeb,
           addr_out => s_addr);
         
in_latch : lat1 port map(
           clk => s_clk,
           din => s_din,
           en => s_in_latch_en,
           dout => s_dout_inlat);
         
out_latch : lat1 port map(
           clk => s_clk,
           din => s_dout_outmux,
           en => s_out_latch_en,
           dout => s_dout_outlat);
         
da_latch : lat1 port map(
           clk => sys_clk,
           din => s_dout_da,
           en => s_da_latch_en,
           dout => s_dout_dalat);

ad_latch : lat1 port map(
           clk => sys_clk,
           din => s_din_adlat,
           en => s_ad_latch_en,
           dout => s_dout_adlat);

adlen_latch : lat1 port map(
           clk => s_clk,
           din => s_din,
           en => s_adlen_latch_en,
           dout => s_adlen);
         
ram0 : RAM_s port map(
           clka => s_clk,
           ena => s_ram0_wen,
           wea => ram_wea,
           addra => s_ram0_cnt_in,
           dina => s_dout_ram0mux,
           clkb => s_clk,
           enb => s_ram0_ren,
           addrb => s_ram0_cnt_out,
           doutb => s_dout_ram0);


ram1 : RAM_s port map(
           clka => s_clk,
           ena => s_ram1_wen,
           wea => ram_wea,
           addra => s_ram1_cnt_in,
           dina => s_dout_ram1mux,
           clkb => s_clk,
           enb => s_ram1_ren,
           addrb => s_ram1_cnt_out,
           doutb => s_dout_ram1);

da_ram : RAM_s port map(
           clka => s_clk,
           ena => s_daram_wen,
           wea => ram_wea,
           addra => s_daram_cnt_in,
           dina => s_dout_ram1,
           clkb => sys_clk,
           enb => s_daram_ren,
           addrb => s_daram_cnt_out,
           doutb => s_dout_da);

ad_ram : RAM_s port map(
           clka => sys_clk,
           ena => s_adram_wen,
           wea => ram_wea,
           addra => s_adram_cnt_in,
           dina => s_dout_adlat,
           clkb => s_clk,
           enb => s_adram_ren,
           addrb => s_adram_cnt_out,
           doutb => s_dout_ad);

ram0_mux : mux0 port map(
           din0 => s_dout_inlat,
           din1 => s_dout_ad,
           sel => s_ram0_mux_s0,
           dout => s_dout_ram0mux);
         
out_mux : mux0 port map(
           din0 => s_dout_ram0,
           din1 => s_dout_ram1,
           sel => s_out_mux_s0, 
           dout => s_dout_outmux);

ram1_mux : mux1 port map(
           din0 => s_dout_filter,
           din1 => s_dout_ram0,
           din2 => s_dout_inlat,
           sel => s_ram1_mux_sel,
           dout => s_dout_ram1mux);

ram0_wr_counter : counter0 port map(
           reset => s_ram0_cnt_reset_in,
           en => s_ram0_cnt_en_in,
           clk => s_clk,    
           cnt => s_ram0_cnt_in);

ram0_rd_counter : counter1 port map(
           reset => s_ram0_cnt_reset_out,
           en => s_ram0_cnt_en_out,
           comp => s_ram0_cnt_in,
           clk => s_clk,    
           cnt => s_ram0_cnt_out);

ram1_wr_counter : counter0 port map(
           reset => s_ram1_cnt_reset_in,
           en => s_ram1_cnt_en_in,
           clk => s_clk,    
           cnt => s_ram1_cnt_in);
         
ram1_rd_counter : counter1 port map(
           reset => s_ram1_cnt_reset_out,
           en => s_ram1_cnt_en_out,
           comp => s_ram1_cnt_in,
           clk => s_clk,    
           cnt => s_ram1_cnt_out);

daram_wr_counter : counter0 port map(
           reset => s_daram_cnt_reset_in,
           en => s_daram_cnt_en_in,
           clk => s_clk,    
           cnt => s_daram_cnt_in);

daram_rd_counter : counter1 port map(
           reset => s_daram_cnt_reset_out,
           en => s_daram_cnt_en_out,
           comp => s_daram_cnt_in,
           clk => sys_clk,
           cnt => s_daram_cnt_out);

adram_wr_counter : counter0 port map(
           reset => s_adram_cnt_reset_in,
           en => s_adram_cnt_en_in,
           clk => sys_clk,
           cnt => s_adram_cnt_in);
         
adram_rd_counter : counter0 port map(
           reset => s_adram_cnt_reset_out,
           en => s_adram_cnt_en_out,
           clk => s_clk,    
           cnt => s_adram_cnt_out);

dec_counter : counter0 port map(
           reset => s_dec_reset,
		   en => s_dec_en,
		   clk => s_clk,
		   cnt => s_dec_out_cnt);

filter : dec_filter port map(
           clk => s_clk,
           en => s_en_filter,
           reset => s_reset_filter,
           din => s_dout_ram0,
           dout => s_dout_filter);
--==============================================================================================================




                                                -- Code Input --



--==============================================================================================================


--for debug 

-- Don't change this----------------
m_debug_header(0)   <= s_clk;   
m_debug_header(1)   <= sys_clk; 
m_debug_led(7)      <= s_reset_b;
------------------------------------
m_debug_led(6 downto 0)     <= s_debug_led(6 downto 0);
s_debug_sw(7 downto 0)      <= m_debug_sw(7 downto 0);
m_debug_header(15 downto 2) <= s_debug_header(15 downto 2);

-- s_debug_led, s_debug_sw, s_debug_header debugging을 위해 활용

end Behavioral;
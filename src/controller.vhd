library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity controller is
    Port ( 
	        s_clk: in STD_LOGIC;  --m_clk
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
           
		    dec_out_cnt : in std_logic_vector(10 downto 0); --dec state clk count signal
			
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
			ram1_cnt_reset_in : out STD_LOGIC; --RAM1 Port A addr counter reset
            ram1_wen : out  STD_LOGIC; --RAM1 write enable
            ram1_cnt_reset_out : out STD_LOGIC; --RAM1 Port B addr counter reset
            ram1_ren : out  STD_LOGIC; --RAM1 read enable
            ram1_cnt_en_out : out  STD_LOGIC; --RAM1 Port B addr counter enable
			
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
end controller;

architecture Behavioral of controller is

type st_mealy is (
IDLE, --IDLE MODE
ST_8254,  ---8254
PC0, PC0W1, PC0W2, PC0R1, PC0R2,  --PC MODE FOR RAM0
PC1, PC1W1, PC1W2, PC1R1, PC1R2,   --PC MODE FOR RAM1
T0, T1, T2, T3, --TRANSFER MODE
DA0, DAW0, DAW1, DAW2, DAR0, DAR1,  --DA MODE
AD0, ADW0, ADR0, ADR1, --AD MODE
DEC00, DEC01, DEC02, DEC1, DEC2, --DECIMATION MODE
ST_RESET  --RESET
);
type st_pc0 is (I0, R0W0, R0W1);
type st_pc1 is (I1, R1W0, R1W1);

signal state : st_mealy;
signal state_pc0 : st_pc0;
signal state_pc1 : st_pc1;

signal mode_cnt : std_logic := '0';
signal da_mode_cnt : std_logic_vector(2 downto 0) := "000";

signal s_transfer_end : std_logic;
signal s_daram_cnt_in_end : std_logic;
signal s_adram_cnt_in_end : std_logic;
signal s_adram_cnt_out_end : std_logic;
signal s_dec_wen : std_logic;
signal s_dec1_end : std_logic;
signal s_dec2_end : std_logic;

signal s_dec_cnt : std_logic_vector(3 downto 0) := "0000";
signal s_dec_wen_cnt : std_logic_vector(1 downto 0) := "00";
signal s_dec_wen_cnt_en : std_logic;
signal s_dec_wen_cnt_reset : std_logic;

signal mode_sel : std_logic_vector (8 downto 0); --mode select

component counter2 is
    Port(  clk : in STD_LOGIC;     
           reset : in STD_LOGIC;
		   en : in STD_LOGIC;
		   cnt : out STD_LOGIC_VECTOR (1 downto 0));
end component;

begin

process(sys_reset,s_clk)
begin
    if sys_reset ='0' then
    	state <= ST_RESET;
		state_pc0 <= I0;
		state_pc1 <= I1;
    elsif rising_edge(s_clk) then
        if mode_sel(8) ='1' then
		    state <= ST_RESET;
		else
		    case state is
                --IDLE MODE
                when IDLE =>
                    case mode_sel is
                        when "000000001" =>
                	        state <= ST_8254;
                 	    when "000000010" =>
                		    state <= PC0; 
                	    when "000000100" =>
                		    state <= PC1;
                	    when "000001000" => 
                	        state <= T0;
                	    when "000010000" =>
                		    state <= DA0;
                	    when "001000000" =>
                		    state <= AD0;
                	    when "010000000" =>
                		    state <= DEC00;
                	    when others =>
                		    state <= state;
                    end case;
            	-- 8254 MODE
                when ST_8254 =>
                    if cmd = '0'   then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                --PC MODE RAM0
                when PC0 =>
                    if wen = '1' then
                        state <= PC0W1;
                    elsif ren = '1' then
                        state <= PC0R1;
                    else
                        state <= state;
                    end if;
                when PC0W1 =>
				    if state_pc0 = R0W0 then
					    state <= state;
					else
					    state <= PC0W2;
					end if;
                when PC0W2 =>
                    if cmd = '0' then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                when PC0R1 =>
                    state <= PC0R2;
                when PC0R2 =>
                    if cmd = '0' then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                --PC MODE RAM1
                when PC1 =>
                    if wen = '1' then
                        state <= PC1W1;
                    elsif ren = '1' then
                        state <= PC1R1;
                    else
                        state <= state;
                    end if;
                when PC1W1 =>
				    if state_pc1 = R1W0 then
					    state <= state;
				    else
                        state <= PC1W2;
					end if;
                when PC1W2 =>
                    if cmd = '0'  then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                when PC1R1 =>
                    state <= PC1R2;
                when PC1R2 =>
                    if cmd = '0'   then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                --transfer mode
                when T0 =>
                    if wen = '1' then
                        state <= T1;
                    else
                        state <= state;
                    end if;
                when T1 =>
                    if mode_cnt = '1' then
                        mode_cnt <= '0';
						state <= T2;
					else
					    mode_cnt <= '1';
						state <= state;
					end if;
                when T2 =>
                    if s_transfer_end = '1' then
                        state <= T3;
                    else
                        state <= state;
                    end if;
		    	when T3 =>
		    	    if mode_cnt = '1' then
                        mode_cnt <= '0';
						state <= IDLE;
					else
					    mode_cnt <= '1';
						state <= state;
					end if;
                --DA mode
                when DA0 =>
                    if ren = '1' then
                        state <= DAW0;
                    else
                        state <= state;
                    end if;
                when DAW0 =>
				    if mode_cnt = '1' then
                        mode_cnt <= '0';
						state <= DAW1;
					else
					    mode_cnt <= '1';
						state <= state;
					end if;
                when DAW1 =>
                    if mode_sel(5) = '1' then
                        state <= IDLE;
                    elsif s_daram_cnt_in_end = '1' then
                        state <= DAW2;
                    else
                        state <= state;
                    end if;
		    	when DAW2 =>
		    	    if mode_cnt = '1' then
                        mode_cnt <= '0';
						state <= DAR0;
					else
					    mode_cnt <= '1';
						state <= state;
					end if;
                when DAR0 =>
                    if mode_sel(5) = '1' then
                        state <= IDLE;
					elsif da_mode_cnt = "111" then
                        da_mode_cnt <= "000";
						state <= DAR1;
					else
					    da_mode_cnt <= da_mode_cnt + 1;
						state <= state;
					end if;
                when DAR1 =>
				    if mode_sel(5) = '1' then
					    state <= IDLE;
					else
                        state <= state;
					end if;
                -- AD mode
                when AD0 =>
                    if wen = '1' then
                        state <= ADW0;
                    else
                        state <= state;
                    end if;
                when ADW0 =>
		    	    if s_adram_cnt_in_end = '1' then
                        state <= ADR0;
                    else
                        state <= state;
                    end if;
                when ADR0 =>
				    if mode_cnt = '1' then
                        mode_cnt <= '0';
						state <= ADR1;
					else
					    mode_cnt <= '1';
						state <= state;
					end if;
                when ADR1 =>
                    if s_adram_cnt_out_end = '1' then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
		    	--DECIMATION MODE	    
                when DEC00 =>
                    state <= DEC01;
                when DEC01 =>
                    state <= DEC02;
				when DEC02 =>
				    state <= DEC1;
                when DEC1 =>
					if s_dec1_end = '1' then
					    s_dec_cnt <= "0000";
                        state <= DEC2;
                    else
						s_dec_cnt <= s_dec_cnt + 1;
						state <= state;
                    end if;
                when DEC2 =>
		    	    if s_dec2_end = '1' then
						state <= IDLE;
                    else
                        state <= state;
                    end if;
            	--reset
                when ST_RESET =>
				    s_dec_cnt <= "0000";
					da_mode_cnt <= "000";
					mode_cnt <= '0';
                    if cmd = '0' then
                        state <= IDLE;
                    else
                        state <= state;
                    end if;
                --otherwise
                when others =>
                    state <= IDLE;
            end case;
			
			case state_pc0 is
			    when I0 =>
				    if cs(1) = '1' and cmd = '1' and wen = '1' then
					    state_pc0 <= R0W0;
					else
					    state_pc0 <= state_pc0;
					end if;
				when R0W0 =>
					state_pc0 <= R0W1;
				when R0W1 =>
				    if state = IDLE or mode_sel(1) = '1' or state = PC0W2 then
					    state_pc0 <= state_pc0;
					else
					    state_pc0 <= I0;
				    end if;
				when others =>
				    state_pc0 <= I0;
			end case;
			
			case state_pc1 is
			    when I1 =>
				    if cs(2) = '1' and cmd = '1' and wen = '1' then
					    state_pc1 <= R1W0;
					else
					    state_pc1 <= state_pc1;
					end if;
				when R1W0 =>
				    state_pc1 <= R1W1;
				when R1W1 =>
				    if state = IDLE or mode_sel(2) = '1' or state = PC1W2 then
					    state_pc1 <= state_pc1;
					else
					    state_pc1 <= I1;
					end if;
				when others =>
				    state_pc1 <= I1;
			end case;
		end if;
    end if;
end process;

in_latch_en <= '1' when state = PC0 or state = PC1 else '0';
out_latch_en <= '1' when state = PC0R1 or state = PC1R1 else '0';
out_mux_s0 <= '1' when mode_sel(2) = '1' else '0';
tri_buffer_en <= '1' when state = PC0R2 or state = PC1R2 else '0';

ram0_mux_s0 <= '1' when state = AD0 or state = ADW0
                     or state = ADR0 or state = ADR1 else '0';
					 
ram0_cnt_en_in <= '1' when state = PC0W1 or state = ADR1 else '0';
ram0_cnt_reset_in <= '1' when state = ST_RESET or state = AD0 or state_pc0 = R0W0 else '0';
ram0_wen <= '1' when state = PC0W1 or state = ADR1 else '0';

ram0_cnt_en_out <= '1' when state = PC0R1 or state = T1 or state = T2 or state = DEC01 or state = DEC02 or state = DEC1 or state = DEC2 else '0';
ram0_cnt_reset_out <= '1' when state = ST_RESET or state = AD0 or state = T0 or state = DEC00 or state_pc0 = R0W0 else '0';
ram0_ren <= '1' when state = PC0 or state = T1 or state = T2 or state = T3 or state = DEC01 or state = DEC02 or state = DEC1 or state = DEC2 else '0';

ram1_mux_sel(1) <= '1' when mode_sel(2) ='1' else '0';
ram1_mux_sel(0) <= '1' when state = T0 or state = T1 or state = T2 or state = T3 else '0';

ram1_cnt_en_in <= '1' when state = PC1W1 or state = T2 or state = T3 or s_dec_wen = '1' else '0';
ram1_cnt_reset_in <= '1' when state = ST_RESET or state = T0 or state = DEC00 or state_pc1 = R1W0 else '0';
ram1_wen <= '1' when state = PC1W1 or state = T2 or state = T3 or s_dec_wen = '1' else '0';

ram1_cnt_en_out <= '1' when state = PC1R1 or state = DAW0 or state = DAW1 else '0';
ram1_cnt_reset_out <= '1' when state = ST_RESET or state = T0 or state = DA0 or state = DEC00 or state_pc1 = R1W0 else '0';
ram1_ren <= '1' when state = PC1 or state = DAW0 or state = DAW1 or state = DAW2 else '0';

da_latch_en <= '1' when state = DAR1 else '0';

daram_cnt_en_in <= '1' when state = DAW1 or state = DAW2 else '0';
daram_cnt_reset_in <= '1' when state = ST_RESET or state = DA0 else '0';
daram_wen <= '1' when state = DAW1 or state = DAW2 else '0';

daram_cnt_en_out <= '1' when state = DAR0 or state = DAR1 else '0';
daram_cnt_reset_out <= '1' when state = ST_RESET or state = DA0 else '0';
daram_ren <= '1' when state = DAR0 or state = DAR1 else '0';

s_daram_cnt_in_end <= '1' when ram1_cnt_out = (ram1_cnt_in - 1) else '0';

ad_latch_en <= '1' when state = AD0 or state = ADW0 else '0';
s_adlen_latch_en <= '1' when state = AD0 else '0';

adram_cnt_en_in <= '1' when state = ADW0 else '0';
adram_wen <= '1' when state = ADW0 else '0';
adram_cnt_reset_in <= '1' when state = ST_RESET or state = AD0 else '0';

adram_cnt_en_out <= '1' when state = ADR0 or state = ADR1 else '0';
adram_cnt_reset_out <= '1' when state = ST_RESET or state = AD0 else '0';
adram_ren <= '1' when state = ADR0 or state = ADR1 else '0';

s_adram_cnt_in_end <= '1' when adram_cnt_in = "000"&adlen else '0';
s_adram_cnt_out_end <= '1' when adram_cnt_out = (adram_cnt_in + 1)  else '0';

reset_filter <= '1' when state = IDLE or dec_out_cnt > (ram0_cnt_in - 1) else '0';
en_filter <= '1' when state = IDLE or state = DEC1 or state = DEC2 else '0';

s_transfer_end <= '1' when ram0_cnt_out = (ram0_cnt_in - 1) else '0';

dec_en <= '1' when state = DEC1 or state = DEC2 else '0';
dec_reset <= '1' when state =DEC00 else '0';
s_dec_wen_cnt_en <= '1' when state = DEC2 else '0';
s_dec_wen_cnt_reset <= '1' when state = DEC00 else '0';
s_dec_wen <= '1' when  (s_dec_wen_cnt = "00" and state = DEC2) else '0';
s_dec1_end <= '1' when s_dec_cnt = "1000" else '0';
s_dec2_end <= '1' when (dec_out_cnt = ram0_cnt_in + 8) else '0';

mode_sel <= cs when cmd = '1' else (others=>'0');

dec_wen_counter : counter2 port map(
        clk => s_clk,     
        reset => s_dec_wen_cnt_reset,
	    en => s_dec_wen_cnt_en,
		cnt => s_dec_wen_cnt);

end Behavioral;
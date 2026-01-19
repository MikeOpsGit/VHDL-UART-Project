library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity receiver is
    generic(
        DBIT: integer := 8; -- Number of Data Bits in Frame
        SB_TICK: integer := 16 -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    );
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        rx: in std_logic; -- receiver current input bit value
        s_tick: in std_logic; -- Oversampled Baud Gen output
        
        -- Outputs
        --dout: out std_logic_vector(7 downto 0); -- vector output
        dout: out std_logic; -- bit output
        rx_done_tick : out std_logic;
        
        -- debug
        main_state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        sample_count : out unsigned(5 downto 0);
        Debug_Register : out std_logic_vector(7 downto 0);
        
        -- Inputs
        FIFO_full: in std_logic -- if FIFO reports full
        
    );
end receiver;

architecture arch of receiver is
    -- Receiver FSM
    type state_type is (idle, start, sample, delay, delay_no_tick, stop);
    signal state_reg, state_next: state_type;

    signal sample_count_reg, sample_count_next: unsigned(5 downto 0); -- Oversample Counter, counts to 16 (0 to 15)
    signal bits_received_count_reg, bits_received_count_next: unsigned(3 downto 0); -- Number of bits received Counter
    signal data_reg, data_next: std_logic_vector(7 downto 0); -- bit register, stores data
begin
    -- Debug Outputs
    Oversample_clk <= s_tick;
    sample_count <= sample_count_reg;
    Debug_Register <= data_reg;
    
    -- Clock Process for states
    process(clk, reset) -- FSMD state and data regs.
    begin
        if (reset = '1') then
            -- Data Flow Stuff
            state_reg <= idle;
            sample_count_reg <= (others => '0');
            bits_received_count_reg <= (others => '0');
            data_reg <= (others => '0');
        elsif (clk'event and clk='1') then
            -- Data Flow Stuff
            state_reg <= state_next;
            sample_count_reg <= sample_count_next;
            bits_received_count_reg <= bits_received_count_next;
            data_reg <= data_next;
        end if;
    end process;

    -- next state logic
    process (state_reg, sample_count_reg, bits_received_count_reg, data_reg, s_tick, rx)
    begin
        -- Initialize next state to what the current state is
        state_next <= state_reg;
        sample_count_next <= sample_count_reg;
        bits_received_count_next <= bits_received_count_reg;
        data_next <= data_reg;
        
        -- Data Currently Being Worked on, reset to 0
        rx_done_tick <= '0';

        case state_reg is
            when idle => -- On start, wait for stop bit
                main_state <= "00";
                if (rx = '0') then
                    -- When start bit received: reset counter and move to next state
                    state_next <= start;
                    sample_count_next <= (others => '0');
                end if;
            when start =>
                main_state <= "01";
                if (s_tick = '1') then -- On Baud Gen Tick
                    if (sample_count_reg = 8-1) then
						-- When counter reaches 7:
							-- reset counter and bits received counter
							-- go to next state.
                        state_next <= sample;
                        sample_count_next <= (others => '0');
                        bits_received_count_next <= (others => '0');
                    else -- Else count up
                        sample_count_next <= sample_count_reg + 1;
                    end if;
                end if;
            when sample =>
                main_state <= "10";
                    
                if (s_tick = '1') then -- On Baud Gen Tick
                    if (sample_count_reg = 16-1) then
						 -- When counter reaches 15:
						     -- Mark Data shift in progress
							 -- reset sample counter
							 -- shift in rx bit (take sample)             
							 
                        -- Reset Sample Counter
                        sample_count_next <= (others => '0');
                        
                        -- Default next state to a delay without rx_done_tick
                        state_next <= delay_no_tick;
                        
                        -- Sample data if FIFO not full
                        if (FIFO_full = '0') then
                            data_next <= data_next(6 downto 0) & rx;
							state_next <= delay; -- Delay rx_done_tick by 1 Clk Cycle
                        end if;
						
						-- Increment bits received counter, unless at max
                        if (bits_received_count_reg /= DBIT) then
                            bits_received_count_next <= bits_received_count_reg + 1;
                        end if;
                    else
                        sample_count_next <= sample_count_reg + 1;
                    end if;
                end if;
            when delay =>
                -- flag rx_done_tick for 1 clock cycle
				rx_done_tick <= '1';
				dout <= rx;
                    
				-- If 8 bits received goto stop state, else back to sample state
				if (bits_received_count_reg = DBIT) then
					state_next <= stop;
				else --  Else count up.
					state_next <= sample;
				end if;
            when delay_no_tick =>
				-- If 8 bits received goto stop state, else back to sample state
				if (bits_received_count_reg = DBIT) then
					state_next <= stop;
				else
					state_next <= sample;
				end if;
                
            when stop =>
                main_state <= "11";
                if (s_tick = '1') then -- On Baud Gen Tick
					 -- When last stop bit recieved:
						-- output rx_done_tick 1 and goto idle.
                    if (sample_count_reg = SB_TICK-1) then
                        state_next <= idle;
                    else --  Else count up.
                        sample_count_next <= sample_count_reg + 1;
                    end if;
                end if;
        end case;
    end process;
    
    --dout <= data_reg;
end arch;
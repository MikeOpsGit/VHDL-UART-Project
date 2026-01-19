library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity transmitter is
    generic(
        DBIT: integer := 8; -- Number of Data Bits in Frame
        SB_TICK: integer := 16 -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    );
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        s_tick: in std_logic; -- Oversampled Baud Gen output
        
        -- debug
        main_state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        sample_count : out std_logic_vector(5 downto 0);
        Debug_Register : out std_logic_vector(7 downto 0);
		
		-- Inputs
		din: in std_logic; -- data bits input
        FIFO_Empty: in std_logic; -- if FIFO reports full
        
        -- Outputs
		tx: out std_logic; -- transmitter current output bit value
        tx_done_tick : out std_logic
        
    );
end transmitter;

architecture arch of transmitter is
    type state_type is (idle, start, data, stop);
    signal state_reg, state_next: state_type;
    
    signal sample_count_reg, sample_count_next: unsigned(5 downto 0); -- Oversample Counter, counts to 16 (0 to 15)
    signal bits_transmitted_count_reg, bits_transmitted_count_next: unsigned(2 downto 0); -- Number of bits transmitted Counter
    signal tx_reg, tx_next: std_logic; -- Current transmission output
    signal data_reg, data_next: std_logic_vector(7 downto 0); -- bit register, stores data
begin
    -- Debug Outputs
    Oversample_clk <= s_tick;
    sample_count <= std_logic_vector(sample_count_reg);
    Debug_Register <= data_reg;
    
    -- Clock Process
    process(clk, reset) -- FSMD state and data regs.
    begin
        if (reset = '1') then
            state_reg <= idle;
            sample_count_reg <= (others => '0'); -- slow down the clock
            bits_transmitted_count_reg <= (others => '0'); --for the count of bits
            tx_reg <= '1';
            data_reg <= (others => '0');
        elsif (clk'event and clk='1') then
            state_reg <= state_next;
            sample_count_reg <= sample_count_next;
            bits_transmitted_count_reg <= bits_transmitted_count_next;
            tx_reg <= tx_next;
            data_reg <= data_next;
        end if;
    end process;

    -- next state logic
    process (state_reg, sample_count_reg, bits_transmitted_count_reg, s_tick, tx_reg, FIFO_Empty, din)
    begin
        -- Initialize next state to what the current state is
        state_next <= state_reg;
        sample_count_next <= sample_count_reg;
        bits_transmitted_count_next <= bits_transmitted_count_reg;
        tx_next <= tx_reg;
        data_next <= data_reg;
        
        -- Pulse Initializations
        tx_done_tick <= '0';

        case state_reg is
        when idle => -- On Idle: output '1'. On start: reset counter, load bits and move to next state
            main_state <= "00";
            tx_next <= '1';

            if (FIFO_Empty = '0') then
                state_next <= start;
                sample_count_next <= (others => '0');
            end if;
        when start => -- During start: transmit 0 to write start bit. When counter reaches 16: reset counter and bits received counter, and go to next state. Else count up
            main_state <= "01";
            tx_next <= '0';

            if (s_tick = '1') then
                if (sample_count_reg = 16-1) then --Slowing down the Baud tick
                    state_next <= data;
                    sample_count_next <= (others => '0');
                    bits_transmitted_count_next <= (others => '0');
                else
                    sample_count_next <= sample_count_reg + 1;
                end if;
            end if;
        when data => -- During data: transmit LSB. When counter reaches 16: reset counter, flag next tx bit. Else count up. Goto next state after DBIT bits transmitted
            main_state <= "10";
            tx_next <= din;

            if (s_tick = '1') then
                if (sample_count_reg = 16-1) then
                    sample_count_next <= (others => '0');
                    
                    data_next <= din & data_next(7 downto 1);
                    
                    tx_done_tick <= '1';
                    

                    if (bits_transmitted_count_reg = (DBIT - 1)) then
                            state_next <= stop;
                    else
                            bits_transmitted_count_next <= bits_transmitted_count_reg + 1;
                    end if;
                else
                    sample_count_next <= sample_count_reg + 1;
                end if;
            end if;
        when stop => -- During stop: transmit stop bits. When last stop bit counter ends, goto idle.
            main_state <= "11";
            tx_next <= '1';

            if (s_tick = '1') then
                if (sample_count_reg = (SB_TICK-1)) then
                        state_next <= idle;
                else
                        sample_count_next <= sample_count_reg + 1;
                end if;
            end if;
        end case;
    end process;

    tx <= tx_reg;
end arch;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_transmitter is
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        
        -- Outputs
        tx: out std_logic; -- bit output
        tx_done_tick : out std_logic;
        
        -- debug
        main_state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        sample_count : out unsigned(5 downto 0);
        
        -- Inputs
        FIFO_Empty: in std_logic; -- 1 if FIFO reports full
        din : in std_logic
        
    );
end full_transmitter;

architecture structural of full_transmitter is
    -- Baud Generator
    constant N: integer := 6; -- Number of bits in counter
    constant M: integer := 33; -- Max count number, count up to this number
    component baud_Gen is
        generic(
                N: integer := 6; -- Number of bits in counter
                M: integer := 33 -- Max count number, count up to this number
        );
        port(
                clk, reset: in std_logic;
                max_tick: out std_logic;
                q: out std_logic_vector(N-1 downto 0)
        );
    end component;
    
    -- transmitter
    constant DBIT: integer := 8; -- Number of Data Bits in Frame
    constant SB_TICK: integer := 16; -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    
    component transmitter is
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
            sample_count : out unsigned(5 downto 0);
            
            -- Inputs
            din: in std_logic; -- data bits input
            FIFO_Empty: in std_logic; -- if FIFO reports full
            
            -- Outputs
            tx: out std_logic; -- transmitter current output bit value
            tx_done_tick : out std_logic
        );
    end component;
    -- Connecting signals
	signal baud_clk : std_logic;
	
	-- Testbench signals
	
begin
	-- Baud Generator
    baud_gen_inst : baud_Gen generic map (N => N, M => M)
                                port map (clk => clk, reset => reset, max_tick => baud_clk, q => open);
    
    -- Transmitter
    transmitter_inst : transmitter generic map(DBIT => DBIT, SB_TICK => SB_TICK)
                                      port map(clk => clk, reset => reset, tx => tx, s_tick => baud_clk,
                                               din => din, tx_done_tick => tx_done_tick,
                                               main_state => main_state, Oversample_clk => Oversample_clk, sample_count => sample_count,
                                               FIFO_Empty => FIFO_Empty);
end structural;
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_receiver is
    port(
        -- System Parameters
        clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
        rx: in std_logic; -- receiver current input bit value
        
        -- Outputs
        --dout: out std_logic_vector(7 downto 0); -- vector output
        dout: out std_logic; -- bit output
        rx_done_tick : out std_logic;
        
        -- debug
        main_state : out std_logic_vector(1 downto 0);
        Oversample_clk : out std_logic;
        sample_count : out unsigned(5 downto 0);
        
        -- Inputs
        FIFO_full: in std_logic -- 1 if FIFO reports full
        
    );
end full_receiver;

architecture structural of full_receiver is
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
    
    -- Receiver
    constant DBIT: integer := 8; -- Number of Data Bits in Frame
    constant SB_TICK: integer := 16; -- Number of ticks for stop bits (Oversample Count = 16 ticks = 1 bit)
    
    component receiver is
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
            
            -- Inputs
            FIFO_full: in std_logic -- 1 if FIFO reports full
            
        );
    end component;
    -- Connecting signals
	signal baud_clk : std_logic;
	
	-- Misc Signals
	signal q : std_logic_vector(N-1 downto 0);
	
	-- debug signals
begin
	-- Baud Generator
    baud_gen_inst : baud_Gen generic map (N => N, M => M)
                                port map (clk => clk, reset => reset, max_tick => baud_clk, q => q);
    
    -- Receiver
    receiver_inst : receiver generic map(DBIT => DBIT, SB_TICK => SB_TICK)
                                port map(clk => clk, reset => reset, rx => rx, s_tick => baud_clk,
                                         dout => dout, rx_done_tick => rx_done_tick,
                                         main_state => main_state, Oversample_clk => Oversample_clk, sample_count => sample_count,
                                         FIFO_full => FIFO_full);
end structural;
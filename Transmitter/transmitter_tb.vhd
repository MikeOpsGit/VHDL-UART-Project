library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_transmitter_tb is
end entity full_transmitter_tb;

architecture behavioral of full_transmitter_tb is
    -- Component declaration
    component full_transmitter is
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
    end component;
    
    -- debug signals
    signal main_state : std_logic_vector(1 downto 0);
    signal Oversample_clk : std_logic;
    signal sample_count : unsigned(5 downto 0);

    -- Clock and reset signals
    signal clk: std_logic := '0';
    signal reset: std_logic := '0';

    -- Input signals
    signal tx: std_logic := '1';
    signal FIFO_Empty: std_logic := '0';

    -- Output signals
    signal din: std_logic; -- bit output
    signal tx_done_tick : std_logic;
    
    -- Testbench Signals
    signal FIFO_array : std_logic_vector(7 downto 0) := "10011001";

begin
    -- Unit under test
    uut: full_transmitter port map (
        clk => clk,
        reset => reset,
        tx => tx,
        din => din, tx_done_tick => tx_done_tick,
        main_state => main_state, Oversample_clk => Oversample_clk,sample_count => sample_count,
        FIFO_Empty => FIFO_Empty
    );

    -- Clock Input
    -- (100 MHz)^-1 E9 = 10 ns
    clk_process: process
    begin
        clk <= '0';
        wait for 5 ns;
        clk <= '1';
        if tx_done_tick = '1' then
            FIFO_array <= '0' & FIFO_array(7 downto 1);
        end if;
        wait for 5 ns;
    end process clk_process;
    
    --din_logic : process
    --begin
        --din <= FIFO_array(FIFO_array'low);
        --wait for 10 ns;
        --while true loop
            --wait until rising_edge(tx_done_tick);
            
            
        --end loop;
        --wait; -- wait binary_read 
    --end process din_logic;
    
    --baud_rate : process
    --begin
    
    --end process baud_rate;
    din <= FIFO_array(FIFO_array'low);


    -- Stimulus process
    process
    begin
        FIFO_Empty <= '1';
        reset <= '1';
        wait for 10 ns;
        reset <= '0';
        
        FIFO_Empty <= '0';
        
        -- Wait for full transmission
        for i in 0 to 7 loop
        
            -- Baud rate = 521 clock cycles per bit
            for i in 0 to 520 loop
                wait until rising_edge(clk);
            end loop;
            
        end loop;
        
        FIFO_Empty <= '1';
        
        wait;
    end process;

end architecture behavioral;
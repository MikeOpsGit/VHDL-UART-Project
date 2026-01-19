library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_receiver_tb is
end entity full_receiver_tb;

architecture behavioral of full_receiver_tb is
    -- Component declaration
    component full_receiver is
        port (
            -- System Parameters
            clk, reset: in std_logic;
            rx: in std_logic;
            
            -- Outputs
            --dout: out std_logic_vector(7 downto 0); -- vector output
            dout: out std_logic; -- bit output
            rx_done_tick : out std_logic;
        
            -- debug
            main_state : out std_logic_vector(1 downto 0);
            Oversample_clk : out std_logic;
            sample_count : out unsigned(5 downto 0);
            
            -- Inputs
            FIFO_full: in std_logic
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
    signal receiver_array : std_logic_vector(9 downto 0);
    signal rx: std_logic := '1';
    signal FIFO_full: std_logic := '0';

    -- Output signals
    --signal dout: std_logic_vector(7 downto 0); -- vector output
    signal dout: std_logic; -- bit output
    signal rx_done_tick : std_logic;

begin
    -- Unit under test
    uut: full_receiver port map (
        clk => clk,
        reset => reset,
        rx => rx,
        dout => dout, rx_done_tick => rx_done_tick,
        main_state => main_state, Oversample_clk => Oversample_clk,sample_count => sample_count,
        FIFO_full => FIFO_full
    );

    -- Clock Input
    -- (100 MHz)^-1 E9 = 10 ns
    clk_process: process
    begin
        clk <= '0';
        wait for 5 ns;
        clk <= '1';
        wait for 5 ns;
    end process clk_process;
    
    rx_logic : process
    begin
       rx <= '1';
       wait for 10 ns;
       while true loop
          wait for 1 ps;
          rx <= receiver_array(receiver_array'high);
       end loop;
       wait; -- wait indefinitely
    end process rx_logic;
    
    --baud_rate : process
    --begin
    
    --end process baud_rate;


    -- Stimulus process
    process
    begin
        reset <= '1';
        wait for 10 ns;
        reset <= '0';
        
        FIFO_full <= '0';
        receiver_array <= '0'&"10011001"&'1';
        
        for i in 0 to 9 loop
        
            -- Baud rate = 521 clock cycles
            for i in 0 to 520 loop
                wait until rising_edge(clk);
            end loop;
            
            receiver_array <= receiver_array(8 downto 0) & '0';
        end loop;
        
        FIFO_full <= '1';
        receiver_array <= '0'&"10011001"&'1';
        
        for i in 0 to 9 loop
        
            -- Baud rate = 521 clock cycles
            for i in 0 to 520 loop
                wait until rising_edge(clk);
            end loop;
            
            receiver_array <= receiver_array(8 downto 0) & '0';
        end loop;
        
        wait;
    end process;

end architecture behavioral;
library ieee;
use ieee.std_logic_1164.all;

entity baud_Gen_tb is
end entity baud_Gen_tb;

architecture sim of baud_Gen_tb is

    -- Component Declaration
    component baud_Gen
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

    -- Clock Signal
    signal clk : std_logic := '0';

    -- Reset Signal
    signal reset : std_logic := '0';

    -- Output Signals
    signal max_tick : std_logic;
    signal q : std_logic_vector(5 downto 0);

begin

    -- Instantiate the Unit Under Test (UUT)
    UUT: baud_Gen generic map(N => 6, M => 33) port map(
        clk => clk,
        reset => reset,
        max_tick => max_tick,
        q => q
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

    -- Stimulus Process
    stim_proc : process
    begin
        reset <= '1';
        wait for 10 ns;
        reset <= '0';


        -- Wait for some time to observe the output
        wait for 1000 ns;

        -- End simulation
        wait;
    end process;

end architecture sim;

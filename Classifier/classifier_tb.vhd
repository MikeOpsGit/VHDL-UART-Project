library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity classification_engine_tb is
end classification_engine_tb;

architecture Behavioral of classification_engine_tb is
    -- Component declaration for the DUT
    component classification_engine is
        generic(
            W : integer := 8
        );
        Port (
            clk, reset : in std_logic;
            data_in : in std_logic_vector(W-1 downto 0);
            data_out : out std_logic_vector(W-1 downto 0);
            read_addr : out std_logic_vector(1 downto 0);
            write_addr : out std_logic_vector(1 downto 0);
            move_readin : in std_logic;
            move_readout : out std_logic;
            enable_write : out std_logic;
            empty_tx : out std_logic;
            debug : out std_logic_vector (1 downto 0);
            empty_rx : in std_logic
        );
    end component;
  signal move_readin :  std_logic;
 signal  move_readout :  std_logic;
    -- Clock signal declaration
    signal clk : std_logic := '0';

    -- Reset signal declaration
    signal reset : std_logic := '0';

    -- Input signal declaration
    signal data_in : std_logic_vector(7 downto 0) := (others => '0');

    -- Output signal declaration
    signal data_out : std_logic_vector(7 downto 0);

    -- Address signal declaration
    signal read_addr : std_logic_vector(1 downto 0);
    signal write_addr : std_logic_vector(1 downto 0);

    -- Write enable signal declaration
    signal enable_write : std_logic;
signal debug: std_logic_vector(1 downto 0);
    -- Empty signals declaration
    signal empty_tx : std_logic;
    signal empty_rx : std_logic := '0';

begin
    -- Instantiate the DUT
    uut : classification_engine
    generic map (
        W => 8
    )
    port map (
        clk => clk,
        reset => reset,
        data_in => data_in,
        data_out => data_out,
        read_addr => read_addr,
        move_readin => move_readin,
        move_readout => move_readout,
        write_addr => write_addr,
        enable_write => enable_write,
        empty_tx => empty_tx,
        debug => debug,
        empty_rx => empty_rx
    );

    -- Clock generation process
    process
    begin
        clk <= '1';
        wait for 5 ns;
        clk <= '0';
        wait for 5 ns;
    end process;
    -- Input generation process
     process
    begin
       
        reset <= '1';
        wait for 10 ns;
        reset <= '0';   
        data_in <= x"00";  -- 0   1
        wait for 50 ns;

        data_in <= x"56";  -- 86  10
        wait for 50 ns;

        data_in <= x"AB";  -- 171    11
        wait for 50 ns;

        data_in <= x"FF";  -- 255    11
        wait;
    end process;
end Behavioral;
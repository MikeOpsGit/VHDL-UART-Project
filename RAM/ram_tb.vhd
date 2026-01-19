library ieee;
use ieee.std_logic_1164.all;

entity ram_tb is
end entity ram_tb;

architecture sim of ram_tb is
  -- Component declaration
  component ram
      port (
                -- System Parameters
                clk, reset : in std_logic;
                
                -- Debug
                
                -- FSM Side
                Write : in std_logic_vector(7 downto 0);
                Write_Address : in std_logic_vector(1 downto 0);
                Read_Address : in std_logic_vector(1 downto 0);
                Enable_Write : in std_logic;
                
                -- Classifier Side
                dataOut : out std_logic_vector(7 downto 0)
      );
  end component;
  
  -- Importing signals from DUT
  signal clk : std_logic;
  signal reset : std_logic;
  signal Write : std_logic_vector(7 downto 0) := (others => '0');
  signal Write_Address : std_logic_vector(1 downto 0) := (others => '0');
  signal Read_Address : std_logic_vector(1 downto 0) := (others => '0');
  signal Enable_Write : std_logic := '0';
  signal dataOut : std_logic_vector(7 downto 0) := (others => '0');

begin

  -- Instantiate the DUT
  DUT: ram
    port map (
      clk => clk,
      reset => reset,
      Write => Write,
      Write_Address => Write_Address,
      Read_Address => Read_Address,
      Enable_Write => Enable_Write,
      dataOut => dataOut
    );

  -- Clock generation
  process
  begin
    clk <= '0';
    wait for 5 ns;
    clk <= '1';
    wait for 5 ns;
  end process;

  -- Stimulus process
  process
  begin
    -- Wait for reset to be released
    reset <= '1';
    wait for 10 ns;
    reset <= '0';
    
    Read_Address <= "00";
    
    -- Write to RAM at address 0
    Write_Address <= "00";
    Write <= "10011001";
    Enable_Write <= '1';
    wait for 10 ns;
    Enable_Write <= '0';
    
    Read_Address <= "01";
    
    -- Write to RAM at address 1
    Write_Address <= "01";
    Write <= "10011000";
    Enable_Write <= '1';
    wait for 10 ns;
    Enable_Write <= '0';
    
    Read_Address <= "00";
    
    wait;
  end process;

end architecture sim;
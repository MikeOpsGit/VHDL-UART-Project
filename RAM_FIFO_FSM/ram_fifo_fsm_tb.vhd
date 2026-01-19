library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RAM_FIFO_FSM_tb is
end entity RAM_FIFO_FSM_tb;

architecture Behavioral of RAM_FIFO_FSM_tb is

    -- Component Declaration
    component RAM_FIFO_FSM is
        port (
            -- System Parameters
            clk, reset : in std_logic;
            
            -- Debug
            Current_State : out std_logic_vector(1 downto 0);
            Debug_Register : out std_logic_vector(7 downto 0);
            counter: out unsigned(3 downto 0);
            
            -- FIFO Side
            DataOut : out std_logic;
            Move_Write_Ptr : out std_logic;
            FIFO_full : in std_logic;
            
            -- RAM
            DataIn : in std_logic_vector(7 downto 0);
            
            -- Classifier
            RAM_Empty : in std_logic;
            Move_Read_Out : out std_logic
        );
    end component RAM_FIFO_FSM;

    -- System Parameters
    signal clk, reset : std_logic := '0';
    
    -- Debug
    signal Current_State : std_logic_vector(1 downto 0);
    signal Debug_Register : std_logic_vector(7 downto 0);
    signal counter: unsigned(3 downto 0);

    -- Inputs
    signal DataIn : std_logic_vector(7 downto 0) := (others => '0');
    signal FIFO_full : std_logic := '0';
    signal RAM_Empty : std_logic := '1';

    -- Outputs
    signal DataOut : std_logic;
    signal Move_Write_Ptr : std_logic;
    signal Move_Read_Out : std_logic;

begin

    -- Instantiate the Design Under Test (DUT)
    uut : RAM_FIFO_FSM
        port map (
            clk => clk,
            reset => reset,
            DataIn => DataIn,
            FIFO_full => FIFO_full,
            RAM_Empty => RAM_Empty,
            DataOut => DataOut,
            Move_Write_Ptr => Move_Write_Ptr,
            Move_Read_Out => Move_Read_Out,
            Current_State => Current_State,
            Debug_Register => Debug_Register, counter => counter
        );

    clk_process: process
    begin
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
    end process clk_process;

    -- Stimulus Process
    process
    begin
        -- Set Flags
        RAM_Empty <= '0';
        FIFO_full <= '0';
        
        reset <= '1';
        wait for 10 ns;
        reset <= '0';
        
        
        -- Insert Data into RAM
        DataIn <= "10111001";
        
        wait;
    end process;

end architecture Behavioral;

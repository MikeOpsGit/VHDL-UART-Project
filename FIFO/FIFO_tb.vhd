library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity FIFO_Buffer_TB is
end entity FIFO_Buffer_TB;

architecture Behavioral of FIFO_Buffer_TB is

    -- Component Declaration
    component FIFO_Buffer is
        port (
            -- System Parameters
            clk, reset : in std_logic;
            
            -- Debug
            registry : out std_logic_vector(7 downto 0);
            write : out std_logic_vector(3 downto 0);
            read : out std_logic_vector(3 downto 0);
            
            -- Rx Side
            dataIn : in std_logic;
            Move_Write_Rx : in std_logic;
            full : out std_logic;
            
            -- FSM Side
            dataOut : out std_logic;
            Move_Read_FSM : in std_logic;
            empty : out std_logic 
        );
    end component;
    -- Debug
    signal registry : std_logic_vector(7 downto 0);
    signal write : std_logic_vector(3 downto 0);
    signal read : std_logic_vector(3 downto 0);

    -- Inputs
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal dataIn : std_logic := '0';
    signal Move_Write_Rx : std_logic := '0';
    signal Move_Read_FSM : std_logic;

    -- Outputs
    signal full : std_logic;
    signal dataOut : std_logic;
    signal empty : std_logic;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: FIFO_Buffer port map (
        clk => clk,
        reset => reset,
        registry => registry, write => write, read => read,
        dataIn => dataIn,
        Move_Write_Rx => Move_Write_Rx,
        Move_Read_FSM => Move_Read_FSM,
        full => full,
        dataOut => dataOut,
        empty => empty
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

    -- Stimulus process
    process
    begin
        Move_Read_FSM <= '0';
        reset <= '1';
        wait for 10 ns;
        reset <= '0';
        
        wait for 10 ns;
        
        
        dataIn <= '1';
        Move_Write_Rx <= '1';
        Move_Read_FSM <= '1';
        wait for 10 ns;
        Move_Read_FSM <= '0';
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '0';
        Move_Write_Rx <= '1';
        Move_Read_FSM <= '1';
        wait for 10 ns;
        Move_Read_FSM <= '0';
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '1';
        Move_Write_Rx <= '1';
        Move_Read_FSM <= '1';
        wait for 10 ns;
        Move_Read_FSM <= '0';
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '0';
        Move_Write_Rx <= '1';
        wait for 10 ns;
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '1';
        Move_Write_Rx <= '1';
        Move_Read_FSM <= '1';
        wait for 10 ns;
        Move_Read_FSM <= '0';
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '0';
        Move_Write_Rx <= '1';
        wait for 10 ns;
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '1';
        Move_Write_Rx <= '1';
        Move_Read_FSM <= '1';
        wait for 10 ns;
        Move_Read_FSM <= '0';
        Move_Write_Rx <= '0';
        wait for 10 ns;
        
        dataIn <= '1';
        Move_Write_Rx <= '1';
        wait for 10 ns;
        Move_Write_Rx <= '0';
        wait for 10 ns;

        wait;
    end process;

end architecture Behavioral;

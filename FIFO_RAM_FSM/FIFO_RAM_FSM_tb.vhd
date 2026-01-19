library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_FIFO_RAM_FSM is
end entity tb_FIFO_RAM_FSM;

architecture testbench of tb_FIFO_RAM_FSM is
    -- Component Declaration
    component FIFO_RAM_FSM is
    port (
        -- System Parameters
        clk, reset : in std_logic;
    
        -- Debug
        Internal_Register : out std_logic_vector(7 downto 0);
        Internal_Register_next : out std_logic_vector(7 downto 0);
        state : out std_logic_vector(1 downto 0);
        bits_received_count : out std_logic_vector(3 downto 0);
        Debug_Write_Ptr : out std_logic_vector(1 downto 0);
        Debug_Read_Ptr : out std_logic_vector(1 downto 0);
        Debug_Empty : out std_logic;
    
        -- FIFO Side
        DataIn : in std_logic;
        Move_Read_Out : out std_logic;
        FIFO_Empty : in std_logic;
        
        -- RAM
        Enable_Write : out std_logic;
        DataOut : out std_logic_vector(7 downto 0);
        Write_Address : out std_logic_vector(1 downto 0);
        
        -- Classifier
        Read_Address : out std_logic_vector(1 downto 0);
        Move_Read_In : in std_logic;
        RAM_Empty : out std_logic
    );
    end component;

    -- Testbench Signals
        -- System Parameters
        signal clk : std_logic := '0';
        signal reset : std_logic := '0';
        
        -- Debug
        signal Internal_Register : std_logic_vector(7 downto 0);
        signal Internal_Register_next : std_logic_vector(7 downto 0);
        signal state : std_logic_vector(1 downto 0);
        signal bits_received_count : std_logic_vector(3 downto 0);
        signal Debug_Write_Ptr : std_logic_vector(1 downto 0);
        signal Debug_Read_Ptr : std_logic_vector(1 downto 0);
        signal Debug_Empty : std_logic;
        
        -- FIFO Side
        signal DataIn : std_logic := '0';
        signal Move_Read_Out : std_logic;
        signal FIFO_Empty : std_logic := '1';
        
        -- RAM
        signal Enable_Write : std_logic := '0';
        signal DataOut : std_logic_vector(7 downto 0) := (others => '0');
        signal Write_Address : std_logic_vector(1 downto 0) := (others => '0');
        
        -- Classifier
        signal Read_Address : std_logic_vector(1 downto 0) := (others => '0');
        signal Move_Read_In : std_logic;
        signal RAM_Empty : std_logic := '1';
        
        -- Testbench Exclusive
        signal DataIn_array : std_logic_vector(7 downto 0);

begin
    -- DUT Instantiation
    DUT : FIFO_RAM_FSM
    port map (
        clk => clk,
        reset => reset,
        Internal_Register => Internal_Register, Internal_Register_next=> Internal_Register_next, state => state, bits_received_count => bits_received_count,
        Debug_Write_Ptr => Debug_Write_Ptr, Debug_Read_Ptr => Debug_Read_Ptr, Debug_Empty => Debug_Empty,
        DataIn => DataIn,
        Move_Read_Out => Move_Read_Out,
        FIFO_Empty => FIFO_Empty,
        Enable_Write => Enable_Write,
        DataOut => DataOut,
        Write_Address => Write_Address,
        Read_Address => Read_Address,
        Move_Read_In => Move_Read_In,
        RAM_Empty => RAM_Empty
    );

    -- Clock Process
    clk_process: process
    begin
		clk <= '0';
		wait for 5 ns;
		clk <= '1';
		wait for 5 ns;
    end process clk_process;   

    rx_logic : process
    begin
       DataIn  <= '0';
       wait for 10 ns;
       while true loop
          wait for 1 ps;
          DataIn <= DataIn_array(DataIn_array'high);
       end loop;
       wait; -- wait indefinitely
    end process rx_logic;
    
    stim_proc: process
    begin
        -- Reset
        reset <= '1';
        wait for 10 ns;
        reset <= '0';

        FIFO_Empty <= '0';
        DataIn_array <= "10011001";
        
        for i in 0 to 7 loop
            wait until rising_edge(clk);
            DataIn_array <= DataIn_array(6 downto 0) & '0';
        end loop;
        
        wait for 50 ns;
        
        FIFO_Empty <= '1';
        DataIn_array <= "10011001";
        
        for i in 0 to 7 loop
            wait until rising_edge(clk);
            DataIn_array <= DataIn_array(6 downto 0) & '0';
        end loop;
        

        wait;
    end process;

end architecture testbench;
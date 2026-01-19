library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity full_uart_tb is
end entity full_uart_tb;

architecture behavioral of full_uart_tb is
    -- Component declaration
    component full_uart is
        port(
            -- System Parameters
            clk, reset: in std_logic; -- Clock input needs to be 16 x baud rate
            rx: in std_logic; -- receiver current input bit value
            
            -- Outputs
            dataOut: out std_logic;
            
            -- debug
            state : out std_logic_vector(1 downto 0);
            Oversample_clk : out std_logic;
        
            Counter : out std_logic_vector(5 downto 0);
        
            Empty_Flag : out std_logic;
            Full_Flag : out std_logic;
            
            Write_Pulse : out std_logic;
            Read_Pulse : out std_logic;
            
            Data_Set_1 : out std_logic_vector(7 downto 0);
            Data_Set_2 : out std_logic_vector(7 downto 0);
            Data_Set_3 : out std_logic_vector(7 downto 0);
            Data_Single_1 : out std_logic;
            
            R_Ptr : out std_logic_vector(3 downto 0);
            W_Ptr : out std_logic_vector(3 downto 0)
        );
    end component;

    -- Input and Output signals
    signal dataOut: std_logic;
    
    -- debug signals
    signal state : std_logic_vector(1 downto 0);
    signal Oversample_clk : std_logic;
        
    signal Counter : std_logic_vector(5 downto 0);
        
    signal Empty_Flag : std_logic;
    signal Full_Flag : std_logic;
        
    signal Write_Pulse : std_logic;
    signal Read_Pulse : std_logic;
            
    signal Data_Set_1 : std_logic_vector(7 downto 0);
    signal Data_Set_2 : std_logic_vector(7 downto 0);
    signal Data_Set_3 : std_logic_vector(7 downto 0);
    signal Data_Single_1 : std_logic;
    
    signal R_Ptr : std_logic_vector(3 downto 0);
    signal W_Ptr : std_logic_vector(3 downto 0);

    -- System Parameters
    signal clk, reset: std_logic := '0';
    signal rx: std_logic := '1';
    
    -- Testbench signals
    signal receiver_array : std_logic_vector(9 downto 0);

begin
    -- Unit under test
    uut: full_uart port map (
        dataOut => dataOut,
        
        state => state, Oversample_clk => Oversample_clk, Counter => Counter,
        Empty_Flag => Empty_Flag, Full_Flag => Full_Flag, Write_Pulse => Write_Pulse,
        Data_Set_1 => Data_Set_1, Data_Set_2 => Data_Set_2, Data_Set_3 => Data_Set_3, Data_Single_1 => Data_Single_1, R_Ptr => R_Ptr, W_Ptr => W_Ptr,
        
        clk => clk, reset => reset, rx => rx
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
          rx <= receiver_array(receiver_array'low);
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
        
        receiver_array <= '1'&"10111001"&'0';
        
        for i in 0 to 9 loop
        
            -- Baud rate = 521 clock cycles
            for i in 0 to 520 loop
                wait until rising_edge(clk);
            end loop;
            
            receiver_array <= '1' & receiver_array(9 downto 1);
        end loop;
        
        --Move_Read <= '0';
        --receiver_array <= '0'&"10011001"&'1';
        
        --for i in 0 to 9 loop
        
            -- Baud rate = 521 clock cycles
            --for i in 0 to 520 loop
                --wait until rising_edge(clk);
            --end loop;
            
            --receiver_array <= receiver_array(8 downto 0) & '0';
        --end loop;
        
        wait;
    end process;

end architecture behavioral;
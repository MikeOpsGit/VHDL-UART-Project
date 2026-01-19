library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity FIFO_Buffer is
port (
    -- System Parameters
    clk, reset : in std_logic;
    
    -- Debug
    registry : out std_logic_vector(7 downto 0);
    write : out std_logic_vector(3 downto 0);
    read : out std_logic_vector(3 downto 0);
    Move_Read_FSM_Debug : out std_logic;
    Debug_Empty : out std_logic;
    Debug_Full : out std_logic;
    Write_Pulse : out std_logic;
    state : out std_logic_vector(1 downto 0);
    
    -- Rx Side
    dataIn : in std_logic;
    Move_Write_Rx : in std_logic;
    full : out std_logic;
    
    -- FSM Side
    dataOut : out std_logic;
    Move_Read_FSM : in std_logic;
    empty : out std_logic
);
end entity FIFO_Buffer;

-- Rx Logic:
    -- When Move_Write_Rx <= '1';
        -- Load 1 bit into register
        -- Move counter write pointer
    -- When Registry Full
        -- Send Full <= '1'
        -- Don't increment write pointer
        
-- FSM Logic;
    -- Every rising clk
        -- Increment Read Pointer
    -- When read reaches end
        -- Send empty <= '1'
        -- Don't increment read pointer

architecture Behavioral of FIFO_Buffer is
    -- FSMs
    type write_type is (idle, load, increment);
    signal write_reg, write_next: write_type;
    
    -- Data
    signal data_reg, data_next : std_logic_vector(7 downto 0);
    
    -- Pointers
    signal write_pointer_reg, write_pointer_next: std_logic_vector(3 downto 0) := "0000"; -- bit register, stores data
    signal read_pointer_reg, read_pointer_next: std_logic_vector(3 downto 0) := "0000"; -- bit register, stores data
    
    -- signal
    signal internal_full : std_logic;
    signal internal_empty : std_logic;
    
begin
    -- Debug Assignments
    registry <= data_reg;
    write <= write_pointer_reg;
    read <= read_pointer_reg;
    Move_Read_FSM_Debug <= Move_Read_FSM;
    Debug_Empty <= internal_empty;
    Debug_full <= internal_full;
    Write_Pulse <= Move_Write_Rx;

    ------------------------------------------------------------
    -- Clock Logic
    process(clk, reset) -- FSMD state and data regs.
    begin
        if (reset = '1') then
            read_pointer_reg <= (others => '0');
            write_pointer_reg <= (others => '0');
            data_reg <= (others => '0');
            write_reg <= idle;
        elsif rising_edge(clk) then
            if (internal_empty = '0') and (Move_Read_FSM = '1') then
                read_pointer_reg <= read_pointer_next;
            end if;
            
            write_pointer_reg <= write_pointer_next;
            data_reg <= data_next;
            write_reg <= write_next;
        end if;
    end process;
    ------------------------------------------------------------
    -- Rx Logic
        -- When Move_Write_Rx <= '1';
            -- Load 1 bit into register
            -- Move counter write pointer
        -- When Registry Full
            -- Don't increment write pointer
    
    process (write_reg, dataIn, internal_full, Move_Write_Rx)
    begin
        -- Initialize next state to what the current state is
        data_next <= data_reg;
        write_pointer_next <= write_pointer_reg;
        
        -- Write Logic
        case write_reg is
            when idle =>
                state <= "00";
                write_next <= load;
                
            when load =>
                state <= "01";
                if Move_Write_Rx = '1' and internal_full = '0' then
                    --data_reg <= data_next;
                    data_next(to_integer(unsigned(write_pointer_next(2 downto 0)))) <= dataIn;
                    write_next <= increment;
                end if;
                    
            when increment =>
                state <= "10";
                if write_pointer_next = "1111" then
                    write_pointer_next <= (others => '0');
                else
                    write_pointer_next <= std_logic_vector(to_unsigned(to_integer(unsigned(write_pointer_reg)) + 1,write_pointer_next'length));
                end if;
                
                write_next <= idle;
                
        end case;
    end process;
    
    ------------------------------------------------------------
    -- FSM Logic;
        -- Every rising clk
            -- Increment Read Pointer
        -- When read reaches end
            -- Don't increment read pointer
    read_pointer_next <= (others => '0') when read_pointer_reg = "1111"
                         else std_logic_vector(to_unsigned(to_integer(unsigned(read_pointer_reg)) + 1,read_pointer_next'length));
    dataOut <= data_reg(to_integer(unsigned(read_pointer_reg(2 downto 0))));
    ------------------------------------------------------------
    -- Empty / Full Logic
    internal_full <= '1' when write_pointer_reg(write_pointer_reg'high) /= read_pointer_reg(read_pointer_reg'high) and
                     write_pointer_reg(write_pointer_reg'high - 1 downto 0) = read_pointer_reg(read_pointer_reg'high - 1 downto 0)
                else '0';
    internal_empty <= '1' when write_pointer_reg(write_pointer_reg'high) = read_pointer_reg(read_pointer_reg'high) and
                      write_pointer_reg(write_pointer_reg'high - 1 downto 0) = read_pointer_reg(read_pointer_reg'high - 1 downto 0)
                else '0';
    ------------------------------------------------------------
    -- Outputs
    full <= internal_full;
    empty <= internal_empty;
    
end architecture Behavioral;